#!/usr/bin/env python3
"""Mutation testing for the app and every module, using Muter's mutants
(brew install muter-mutation-testing/formulae/muter).

Muter changes the code a little (flips a comparison, swaps `a ? b : c`, removes a
call). If the tests still pass, nothing checks that behaviour: a "survivor".

    scripts/mutation-test.py                 everything (about 15 minutes)
    scripts/mutation-test.py TodayUI App     only these modules
    scripts/mutation-test.py --only DSThread only mutants whose name contains this

Muter builds every mutant into one copy of the code, each switched on by an
environment variable. Muter would then run them one by one through `swift test`;
this runs the built test bundles directly, several at once, which is far quicker.

Each mutant faces its own module's tests first, then the tests of whatever uses
that module, then the app's. A failure counts only if it happens twice, so a test
that fails by chance on a busy Mac doesn't hide a survivor.

Everything is written to build/mutation. The results are in report.txt there.
Known survivors that change nothing anyone could notice are listed, with the
reason, in scripts/mutation-equivalents.json.
"""
import argparse, collections, concurrent.futures, glob, json, os, re, shutil, subprocess, sys, time

project = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
out = os.path.join(project, "build", "mutation")
original, work = os.path.join(out, "project"), os.path.join(out, "work")
parser = argparse.ArgumentParser()
parser.add_argument("modules", nargs="*")
parser.add_argument("--only", default="", help="only mutants whose name contains this")
parser.add_argument("--jobs", type=int, default=max(2, (os.cpu_count() or 4) * 6 // 10))
args = parser.parse_args()
began = time.time()

def run(command, cwd, log):
    path = os.path.join(out, log)
    with open(path, "w") as file:
        if subprocess.run(command, cwd=cwd, stdout=file, stderr=subprocess.STDOUT).returncode:
            sys.exit(f"{' '.join(command[:3])} failed, see {path}\n" + "".join(open(path).readlines()[-25:]))

# 1. Copy the project, let Muter write the mutants, and build the result.
os.makedirs(out, exist_ok=True)
for folder in (original, original + "_mutated", original + "_muter_logs"):
    shutil.rmtree(folder, ignore_errors=True)
os.makedirs(original)
listed = subprocess.run(["git", "ls-files", "-z", "-co", "--exclude-standard", "--", "App", "Config", "Modules", "UITests", "project.yml"],
                        cwd=project, capture_output=True, check=True).stdout
existing = b"\0".join(f for f in listed.split(b"\0") if f and os.path.exists(os.path.join(project.encode(), f)))
subprocess.run(["rsync", "-a", "--files-from=-", "--from0", ".", original + "/"], cwd=project, input=existing, check=True)
with open(os.path.join(original, "muter.conf.yml"), "w") as file:
    file.write("executable: /usr/bin/swift\narguments: [build]\nexclude: [Tests, UITests, Package.swift]\nexcludeCalls: []\ncoverageThreshold: 0\n")
run(["muter", "mutate-without-running", "--skip-coverage", "--skip-update-check"], original, "mutate.log")

def block(text, start):
    """The text between the first { after start and the } that closes it, and where it ends."""
    first = text.index("{", start)
    depth, end = 1, first + 1
    while depth:
        depth += {"{": 1, "}": -1}.get(text[end], 0)
        end += 1
    return first + 1, end - 1

def branches(text, start):
    """Where each branch begins and ends in the `if mutant {} else if mutant {} else {}` at start."""
    found = [block(text, start)]
    while (following := re.match(r"\}\s*else\b", text[found[-1][1]:])):
        found.append(block(text, found[-1][1] + following.end() - 1))
    return found

def unmutated(text):
    """The code with every mutant switched off."""
    while (start := text.find("if __SwiftMutator.")) >= 0:
        last = branches(text, start)[-1]
        text = text[:start] + text[last[0]:last[1]] + text[last[1] + 1:]
    return text

def swap(line, end):
    """(before, after) for the `? b : c` that ends at this column, with b and c swapped."""
    depth, colon = 0, None
    for i in range(end - 1, -1, -1):
        depth += {")": 1, "]": 1, "}": 1, "(": -1, "[": -1, "{": -1}.get(line[i], 0)
        if depth == 0 and colon is None and line[i - 1:i + 2] == " : ":
            colon = i
        elif depth == 0 and colon and line[i - 1:i + 2] == " ? ":
            b, c = line[i + 2:colon - 1], line[colon + 2:end]
            return f"? {b} : {c}", f"? {c} : {b}"
    sys.exit(f"Can't find the ternary in: {line}")

def repair_swaps():
    """When the last part of `a ? b : c` is a calculation, Muter 'swaps' it into
    exactly what it was, and a mutant that changes nothing always survives. Find
    those and swap them properly."""
    repaired = []
    for file in json.load(open(os.path.join(original, "muter-mappings.json")))["mappings"]:
        path = file["mappings"][0]["filePath"]
        source = open(path.replace("project_mutated/", "project/")).read().splitlines()
        text = open(path).read()
        for change in file["mappings"]:
            at = change["position"]
            key = f'"{os.path.basename(path)[:-6]}_{change["mutationOperatorId"]}_{at["line"]}_{at["column"]}_{at["utf8Offset"]}"'
            (start, end), *_, last = branches(text, text.index(key))
            mutated = text[start:end]
            if unmutated(mutated).split() != unmutated(text[last[0]:last[1]]).split():
                continue
            if change["mutationOperatorId"] != "SwapTernary":
                sys.exit(f"{key} is the same as the original code.")
            before, after = swap(source[at["line"] - 1], at["column"] - 1)
            if mutated.count(before) != 1:
                sys.exit(f"{key} is the same as the original code, and can't be repaired.")
            text = text[:start] + mutated.replace(before, after) + text[end:]
            repaired.append(key.strip('"'))
        open(path, "w").write(text)
    print(f"Repaired {len(repaired)} mutants that Muter had left unchanged: {', '.join(repaired)}")

repair_swaps()

# Keep earlier build output, and touch only the files that changed.
os.makedirs(work, exist_ok=True)
subprocess.run(["rsync", "-a", "--checksum", "--delete", "--exclude=.build", "--exclude=/build", "--exclude=*.xcodeproj",
                original + "_mutated/", work + "/"], check=True)
run(["xcodegen", "generate", "--quiet"], work, "xcodegen.log")
package = os.path.join(work, "Modules")
print("Building the mutants...", flush=True)
run(["swift", "build", "--build-tests"], package, "build-modules.log")
run(["xcodebuild", "build-for-testing", "-project", "EMHub.xcodeproj", "-scheme", "EMHubTests", "-destination", "platform=macOS",
     "-derivedDataPath", "build", "CODE_SIGN_IDENTITY=-", "CODE_SIGNING_REQUIRED=NO"], work, "build-app.log")

# 2. Work out which tests can see each module.
targets = {t["name"]: t for t in json.loads(subprocess.run(["swift", "package", "dump-package"], cwd=package, capture_output=True, check=True).stdout)["targets"]}
def uses(name):
    direct = {d["byName"][0] for d in targets[name]["dependencies"] if "byName" in d} & targets.keys()
    return direct.union(*(uses(d) for d in direct))
def tests_for(module):
    if module == "App":
        return [["App"]]
    own = module + "Tests"
    others = sorted(t for t in targets if targets[t]["type"] == "test" and t != own and module in uses(t))
    return [[own], others, ["App"]]

developer = subprocess.run(["xcode-select", "-p"], capture_output=True, text=True, check=True).stdout.strip()
platform = os.path.join(developer, "Platforms/MacOSX.platform/Developer")
helper = os.path.join(developer, "Toolchains/XcodeDefault.xctoolchain/usr/libexec/swift/pm/swiftpm-testing-helper")

def run_tests(target, mutant=None):
    """None if every test passed, otherwise what went wrong."""
    environment = dict(os.environ)
    if mutant:
        environment[mutant] = "1"
    if target == "App":
        command = ["xcrun", "xctest", os.path.join(work, "build/Build/Products/Debug/EMHubTests.xctest")]
    else:
        environment["DYLD_FRAMEWORK_PATH"] = platform + "/Library/Frameworks"
        environment["DYLD_LIBRARY_PATH"] = platform + "/usr/lib"
        bundle = os.path.join(package, ".build/out/Products/Debug", f"{target}.xctest/Contents/MacOS/{target}")
        command = [helper, "--test-bundle-path", bundle, "--testing-library", "swift-testing"]
    try:
        result = subprocess.run(command, env=environment, cwd=package, capture_output=True, timeout=180)
    except subprocess.TimeoutExpired:
        return f"{target}: never finished"
    text = (result.stdout + result.stderr).decode(errors="replace")
    if result.returncode == 0 and re.search(r"Test run with \d+ tests?.* passed", text):
        return None
    failed = sorted(set(re.findall(r"Test (?:\"(.+?)\"|(\S+)) failed after", text)))
    return f"{target}: " + (", ".join(a or b for a, b in failed[:3]) or f"stopped early (exit {result.returncode})")

def judge(mutant):
    for stage, group in enumerate(tests_for(mutant["module"])):
        for target in group:
            if (reason := run_tests(target, mutant["key"])) and run_tests(target, mutant["key"]):
                return stage, reason
    return None, None

# 3. The mutants.
mutants = []
for file in json.load(open(os.path.join(original, "muter-mappings.json")))["mappings"]:
    for change in file["mappings"]:
        path = change["filePath"].split("project_mutated/")[1]
        position = change["position"]
        key = "_".join(map(str, (os.path.basename(path)[:-6], change["mutationOperatorId"], position["line"], position["column"], position["utf8Offset"])))
        module = path.split("/")[2] if path.startswith("Modules/") else "App"
        source = open(os.path.join(original, path)).read().splitlines()[position["line"] - 1].strip()
        if f'"{key}"' not in open(os.path.join(work, path)).read():
            sys.exit(f"Muter listed {key} but it isn't in the code.")
        mutants.append(dict(key=key, module=module, path=path, line=position["line"], source=source,
                            change=change["snapshot"]["description"] if "RemoveSide" not in key else "removed: " + change["snapshot"]["before"][:80]))
if len({m["key"] for m in mutants}) != len(mutants):
    sys.exit("Two mutants share a name, so they can't be told apart.")
unknown = set(args.modules) - {m["module"] for m in mutants}
if unknown:
    sys.exit(f"No mutants in: {', '.join(sorted(unknown))}")
mutants = [m for m in mutants if (not args.modules or m["module"] in args.modules) and args.only in m["key"]]
equivalents = json.load(open(os.path.join(project, "scripts", "mutation-equivalents.json")))
def reason_equivalent(m):
    return next((e["why"] for e in equivalents if e["file"] == m["path"] and e["code"] == m["source"] and e["change"] == m["change"]), None)

with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
    # With no mutant switched on everything must pass, at the same load.
    needed = sorted({t for m in mutants for group in tests_for(m["module"]) for t in group})
    broken = [r for r in pool.map(run_tests, needed * 2) if r]
    if broken:
        sys.exit("The tests fail with no mutant switched on:\n" + "\n".join(broken))
    print(f"Running {len(mutants)} mutants, {args.jobs} at a time...", flush=True)
    for mutant, (stage, reason) in zip(mutants, pool.map(judge, mutants)):
        mutant.update(stage=stage, reason=reason, equivalent=reason_equivalent(mutant))

# 4. The report.
survivors = [m for m in mutants if m["stage"] is None and not m["equivalent"]]
known = [m for m in mutants if m["stage"] is None and m["equivalent"]]
elsewhere = [m for m in mutants if m["stage"]]
lines = [f"{'Module':<24}{'Mutants':>8}{'Caught':>8}{'No effect':>11}{'Survived':>10}"]
for module, group in sorted(collections.Counter(m["module"] for m in mutants).items()):
    count = lambda some: sum(m["module"] == module for m in some)
    lines.append(f"{module:<24}{group:>8}{group - count(survivors) - count(known):>8}{count(known):>11}{count(survivors):>10}")
lines.append(f"{'All':<24}{len(mutants):>8}{len(mutants) - len(survivors) - len(known):>8}{len(known):>11}{len(survivors):>10}")
def describe(m): return f"  {m['path']}:{m['line']}  {m['change']}\n      {m['source'][:170]}"
for title, group in (("Survivors", survivors), ("Caught only by another module's tests", elsewhere)):
    if group:
        lines += ["", f"{title}:"] + [describe(m) + (f"\n      {m['reason']}" if m["reason"] else "") for m in sorted(group, key=lambda m: (m["path"], m["line"]))]
for m in mutants:
    if m["equivalent"] and m["stage"] is not None:
        lines.append(f"\nListed as having no effect, but a test catches it:\n{describe(m)}")
report = "\n".join(lines)
open(os.path.join(out, "report.txt"), "w").write(report + "\n")
json.dump(mutants, open(os.path.join(out, "results.json"), "w"), indent=1)
print(report + f"\n\nTook {(time.time() - began) / 60:.1f} minutes.")
sys.exit(1 if survivors else 0)
