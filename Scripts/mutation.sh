#!/usr/bin/env bash
#
# Measures whether the tests notice when the domain is wrong.
#
#   Scripts/mutation.sh Order              mutate Order's domain, run Order's tests against each
#   Scripts/mutation.sh Order --limit 20   a sample of twenty, the same twenty every time
#   Scripts/mutation.sh Order --min 80     fail if fewer than 80% of the mutants are caught
#
# Coverage says a line ran. This says a test would have failed had the line been wrong: each
# mutant is one operator swapped in one place, and a mutant the suite still passes with is a
# rule nothing checks. One mutant is one run of the module's tests, so sample before running all.

set -uo pipefail

cd "$(dirname "$0")/.."

MODULE="${1:-}"
if [ -z "$MODULE" ] || [ ! -d "Component/$MODULE/Sources/Domain" ]; then
    echo "usage: Scripts/mutation.sh <Component> [--limit N] [--min PERCENT]"
    exit 2
fi
shift

exec python3 -I - "$MODULE" "$@" <<'PY'
import pathlib, random, re, subprocess, sys

module = sys.argv[1]
options = sys.argv[2:]

def option(name, default):
    return int(options[options.index(name) + 1]) if name in options else default

limit = option("--limit", 0)
minimum = option("--min", 0)

SWAPS = [
    (r"==", "!="), (r"!=", "=="),
    (r"<=", "<"), (r">=", ">"),
    (r"(?<![<\-=])>(?![>=])", ">="), (r"(?<![<=])<(?![<=])", "<="),
    (r"&&", "||"), (r"\|\|", "&&"),
    (r"(?<=\s)\+(?=\s)", "-"), (r"(?<=\s)-(?=\s)", "+"),
    (r"\btrue\b", "false"), (r"\bfalse\b", "true"),
]

def code_part(line):
    stripped = line.lstrip()
    if stripped.startswith("//") or stripped.startswith("import "):
        return ""
    return re.sub(r'"(?:[^"\\]|\\.)*"', lambda m: " " * len(m.group(0)), line.split("//")[0])

sites = []
for path in sorted(pathlib.Path(f"Component/{module}/Sources/Domain").rglob("*.swift")):
    for number, line in enumerate(path.read_text().split("\n")):
        code = code_part(line)
        if "<" in code and ">" in code and re.search(r"\w<[\w\[\], :?.]+>", code):
            continue
        for pattern, replacement in SWAPS:
            for match in re.finditer(pattern, code):
                sites.append((path, number, match.start(), match.end(), replacement))

random.Random(0).shuffle(sites)
if limit:
    sites = sites[:limit]
if not sites:
    print(f"Nothing to mutate in {module}.")
    raise SystemExit(2)

log = pathlib.Path(f".test-logs/{module}Tests.log")
caught, survived, invalid = 0, [], 0

for index, (path, number, start, end, replacement) in enumerate(sites, 1):
    original = path.read_text()
    lines = original.split("\n")
    before = lines[number]
    lines[number] = before[:start] + replacement + before[end:]
    try:
        path.write_text("\n".join(lines))
        status = subprocess.run(["Scripts/test.sh", module], capture_output=True).returncode
    finally:
        path.write_text(original)
    where = f"{path}:{number + 1}  {before.strip()[:70]}  [{before[start:end]} -> {replacement}]"
    if status == 0:
        survived.append(where)
        mark = "survived"
    elif status == 2:
        print("The tests could not run. Is another xcodebuild running?")
        raise SystemExit(2)
    elif log.exists() and "build failed" in log.read_text(errors="ignore").lower():
        invalid += 1
        mark = "did not compile"
    else:
        caught += 1
        mark = "caught"
    print(f"[{index}/{len(sites)}] {mark:15} {where}", flush=True)

judged = caught + len(survived)
score = caught / judged * 100 if judged else 0
print()
print(f"{module}: {caught} caught, {len(survived)} survived, {invalid} did not compile")
print(f"mutation score {score:.0f}%")
for where in survived:
    print(f"  survived  {where}")
raise SystemExit(1 if score < minimum else 0)
PY
