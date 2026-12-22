#!/usr/bin/env python3
"""Line coverage per module and for the app target, from the unit tests.

    scripts/coverage.py            run the tests with coverage, then print the report
    scripts/coverage.py --lowest 15   show the 15 least-covered files (default 10)
    scripts/coverage.py --missing [TEXT]   list every line no test runs, in files whose path contains TEXT

Files under Modules/Sources and App/Sources count. Test files are left out.
SwiftUI views count too: the tests draw each screen and press its controls (see
Modules/Tests/ScreenTesting). The app's entry point, EMHubApp.swift, can't be
compiled into a unit test, so it is named in the report instead of counted.

A line counts as covered if any of it ran. A fallback on the same line, such as
the `y` in `x ?? y`, can still be untested, so those are counted on their own.

The builds are kept apart from the ordinary ones, in build/coverage.
"""
import argparse, collections, concurrent.futures, glob, json, math, os, re, subprocess, sys

project = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
root = os.path.join(project, "Modules")
builds = os.path.join(project, "build", "coverage")
parser = argparse.ArgumentParser()
parser.add_argument("--lowest", type=int, default=10)
parser.add_argument("--no-run", action="store_true", help="reuse the last coverage data")
parser.add_argument("--missing", nargs="?", const="", help="list the lines no test runs")
args = parser.parse_args()

if not args.no_run:
    subprocess.run(["xcodegen", "generate", "--quiet"], cwd=project, check=True)
    # Tests run at the same time as each other, so count atomically: ordinary
    # counters lose updates and can even mark a line that never ran as covered.
    commands = {
        "Modules": (root, ["swift", "test", "--scratch-path", os.path.join(builds, "modules"), "--enable-code-coverage",
                           "-Xswiftc", "-Xllvm", "-Xswiftc", "-instrprof-atomic-counter-update-all"]),
        "App": (project, ["xcodebuild", "test", "-project", "EMHub.xcodeproj", "-scheme", "EMHubTests",
                          "-destination", "platform=macOS", "-derivedDataPath", os.path.join(builds, "app"),
                          "-enableCodeCoverage", "YES", "CODE_SIGN_IDENTITY=-", "CODE_SIGNING_REQUIRED=NO"]),
    }
    running = {name: subprocess.Popen(command, cwd=folder, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
               for name, (folder, command) in commands.items()}
    with concurrent.futures.ThreadPoolExecutor() as pool:
        outputs = dict(zip(running, pool.map(lambda p: p.communicate()[0], running.values())))
    failed = [name for name, process in running.items() if process.returncode != 0]
    # A test process that quits early still reports success, so check each one finished.
    for name, output in outputs.items():
        started, finished = output.count("Test run started."), len(re.findall(r"Test run with \d+ tests?", output))
        if name not in failed and (started == 0 or started != finished):
            sys.exit(f"{name}: {started} test runs started but {finished} finished, so the figures can't be trusted.")
    for name in failed:
        lines = outputs[name].splitlines()
        reasons = [l for l in lines if "recorded an issue" in l or ("error:" in l and "[Connection]" not in l)]
        print(f"{name} tests failed:", *(reasons or lines[-60:]), sep="\n", file=sys.stderr)
    if failed:
        sys.exit(1)

# SwiftPM's own report only reads one test bundle, so read them all ourselves.
def bundle(folder, test): return os.path.join(folder, f"{test}.xctest", "Contents", "MacOS", test)

products = os.path.join(builds, "modules", "out", "Products", "Debug")
tests = sorted(d[: -len(".xctest")] for d in os.listdir(products)
               if d.endswith(".xctest") and os.path.isdir(os.path.join(root, "Tests", d[: -len(".xctest")])))
app_profile = max(glob.glob(os.path.join(builds, "app", "Build", "ProfileData", "*", "Coverage.profdata")), key=os.path.getmtime)
# Each set: where its sources are, the profile, and the test binaries.
sets = [
    (os.path.join(root, "Sources") + os.sep, os.path.join(products, "codecov", "default.profdata"), [bundle(products, t) for t in tests]),
    (os.path.join(project, "App") + os.sep, app_profile, [bundle(os.path.join(builds, "app", "Build", "Products", "Debug"), "EMHubTests")]),
]

def export(profile, binaries, *options):
    inputs = [f"-instr-profile={profile}", binaries[0]] + [x for b in binaries[1:] for x in ("-object", b)]
    return subprocess.run(["xcrun", "llvm-cov", "export", *options, *inputs], capture_output=True, text=True, check=True).stdout

# llvm-cov's own totals count `x ?? y` as two lines, so count the lines of the
# file instead, and gather the fallbacks (`y`) that never ran separately.
modules = collections.defaultdict(lambda: [0, 0])
files, missed, fallbacks = [], {}, []
for sources, profile, binaries in sets:
    def counts(name): return name.startswith(sources) and "/App/Tests/" not in name

    lines = collections.defaultdict(lambda: collections.defaultdict(int))
    name = ""
    for line in export(profile, binaries, "-format=lcov").splitlines():
        if line.startswith("SF:"):
            name = os.path.realpath(line[3:])
        elif line.startswith("DA:") and counts(name):
            number, count = map(int, line[3:].split(",")[:2])
            lines[name][number] = max(lines[name][number], count)
    for name, numbers in lines.items():
        short = name[len(sources):] if "/Modules/" in name else os.path.relpath(name, project)
        covered, total = sum(1 for c in numbers.values() if c), len(numbers)
        module = modules[short.split(os.sep)[0]]
        module[0] += covered
        module[1] += total
        files.append((100.0 * covered / total, covered, total, short))
        missed[name] = {n for n, c in numbers.items() if not c}

    # A function inside a line that ran, which itself never ran.
    runs = collections.defaultdict(int)
    for function in json.loads(export(profile, binaries))["data"][0]["functions"]:
        name = os.path.realpath(function["filenames"][0])
        if counts(name):
            runs[(name, *function["regions"][0][:4])] += function["count"]
    for (name, line, column, end, end_column), count in runs.items():
        if count == 0 and line not in missed[name]:
            text = open(name).read().splitlines()[line - 1]
            fallbacks.append((name, line, text[column - 1: end_column - 1 if end == line else None], text.strip()))

# Rounded down, so 100.0% means every line.
def pct(covered, count): return math.floor(1000 * covered / count) / 10 if count else 100.0

print(f"{'Module':<24}{'Lines':>8}{'Covered':>10}{'%':>8}")
for module, (covered, count) in sorted(modules.items()):
    print(f"{module:<24}{count:>8}{covered:>10}{pct(covered, count):>7.1f}%")
total = [sum(v[0] for v in modules.values()), sum(v[1] for v in modules.values())]
print(f"{'All':<24}{total[1]:>8}{total[0]:>10}{pct(*total):>7.1f}%")
print(f"\nLeast covered files (of those with more than 10 lines):")
for percent, covered, count, name in sorted(f for f in files if f[2] > 10)[: args.lowest]:
    print(f"{percent:>6.1f}%  {covered:>4}/{count:<4} {name}")

print("\nNot counted: App/Sources/EMHubApp.swift, the entry point. Only the UI tests (EMHubUITests) run it.")

print(f"Fallbacks that never ran, such as the `y` in `x ?? y`: {len(fallbacks)}. --missing lists them.")

if args.missing is not None:
    print("\nLines no test runs:" if any(missed.values()) else "\nEvery line is run by a test.")
    for name, numbers in sorted(missed.items()):
        if numbers and args.missing in name:
            text = open(name).read().splitlines()
            print(os.path.relpath(name, project))
            for number in sorted(numbers):
                print(f"  {number:>4}  {text[number - 1].strip()[:150]}")
    print("\nFallbacks no test runs:")
    for name, line, fallback, text in sorted(fallbacks):
        if args.missing in name:
            print(f"{os.path.relpath(name, project)}:{line}  {fallback}  |  {text[:170]}")
