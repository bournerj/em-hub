#!/usr/bin/env python3
"""Line coverage per module, from the unit tests.

    scripts/coverage.py            run the tests with coverage, then print the report
    scripts/coverage.py --lowest 15   show the 15 least-covered files (default 10)

Only files under Modules/Sources count. Test files are left out. SwiftUI view
bodies are in the numbers, so UI modules score lower than component modules:
their view models are tested, their views are not (see the snapshot tests).
"""
import argparse, collections, json, os, subprocess, sys

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Modules")
parser = argparse.ArgumentParser()
parser.add_argument("--lowest", type=int, default=10)
parser.add_argument("--no-run", action="store_true", help="reuse the last coverage data")
args = parser.parse_args()

if not args.no_run:
    result = subprocess.run(["swift", "test", "--enable-code-coverage"], cwd=root, capture_output=True, text=True)
    if result.returncode != 0:
        sys.exit(result.stdout[-3000:] + result.stderr[-3000:])
# SwiftPM's own report only reads one test bundle, so read them all ourselves.
products = os.path.join(root, ".build", "out", "Products", "Debug")
profile = os.path.join(products, "codecov", "default.profdata")
tests = sorted(d[: -len(".xctest")] for d in os.listdir(products)
               if d.endswith(".xctest") and os.path.isdir(os.path.join(root, "Tests", d[: -len(".xctest")])))
binaries = [os.path.join(products, f"{t}.xctest", "Contents", "MacOS", t) for t in tests]
command = ["xcrun", "llvm-cov", "export", "-summary-only", f"-instr-profile={profile}", binaries[0]]
for binary in binaries[1:]:
    command += ["-object", binary]
data = json.loads(subprocess.run(command, capture_output=True, text=True, check=True).stdout)["data"][0]["files"]

sources = os.path.realpath(os.path.join(root, "Sources")) + os.sep
modules = collections.defaultdict(lambda: [0, 0])
files = []
for entry in data:
    name = os.path.realpath(entry["filename"])
    if not name.startswith(sources):
        continue
    lines = entry["summary"]["lines"]
    module = name[len(sources):].split(os.sep)[0]
    modules[module][0] += lines["covered"]
    modules[module][1] += lines["count"]
    files.append((lines["percent"], lines["covered"], lines["count"], name[len(sources):]))

def pct(covered, count): return 100.0 * covered / count if count else 100.0

print(f"{'Module':<24}{'Lines':>8}{'Covered':>10}{'%':>8}")
for module, (covered, count) in sorted(modules.items()):
    print(f"{module:<24}{count:>8}{covered:>10}{pct(covered, count):>7.1f}%")
total = [sum(v[0] for v in modules.values()), sum(v[1] for v in modules.values())]
print(f"{'All':<24}{total[1]:>8}{total[0]:>10}{pct(*total):>7.1f}%")
print(f"\nLeast covered files (of those with more than 10 lines):")
for percent, covered, count, name in sorted(f for f in files if f[2] > 10)[: args.lowest]:
    print(f"{percent:>6.1f}%  {covered:>4}/{count:<4} {name}")
