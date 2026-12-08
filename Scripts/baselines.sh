#!/bin/sh
# Stops a commit that lets more through than the last one did.
#
#   Scripts/baselines.sh                            fail if a staged baseline allows more than HEAD's
#   DUNE_FINDS_MORE=1 git commit ...                for the one case below
#
# Dune's baselines record debt in code written before a rule existed: lint findings per file,
# acceptance tests in no feature, types in the wrong layer, dead code. A change pays debt down
# or leaves it alone; it never adds to it, however large the change is.
#
# A number may rise for one reason only: Dune itself now finds more. A rule added or edited in
# dune/rules/ in the same commit is seen and allowed for that rule. An update to Dune's own
# checks is not something this script can see, so that commit says so with DUNE_FINDS_MORE=1.
#
# A file moved in the commit carries its count with it: the same findings under a new path
# are not more findings.

cd "$(git rev-parse --show-toplevel)" || exit 1

exec python3 - <<'PYTHON'
import json
import os
import subprocess
import sys


def at(revision, path):
    shown = subprocess.run(["git", "show", f"{revision}:{path}"], capture_output=True, text=True)
    return json.loads(shown.stdout) if shown.returncode == 0 and shown.stdout.strip() else {}


def staged_rules():
    names = subprocess.run(
        ["git", "diff", "--cached", "--name-only", "--", "dune/rules/"], capture_output=True, text=True
    ).stdout.split()
    return {os.path.basename(name).removesuffix(".json") for name in names}


def staged_moves():
    lines = subprocess.run(
        ["git", "diff", "--cached", "-M", "--name-status", "--diff-filter=R"], capture_output=True, text=True
    ).stdout.splitlines()
    return {new: old for _, old, new in (line.split("\t") for line in lines)}


grew = []
moved = staged_moves()

before, after = at("HEAD", "dune/baseline.json"), at("", "dune/baseline.json")
changed = staged_rules()
for rule, files in after.items():
    if rule in changed:
        continue
    for path, count in files.items():
        allowed = before.get(rule, {}).get(moved.get(path, path), 0)
        if count > allowed:
            grew.append(f"dune/baseline.json: {rule} in {path} goes from {allowed} to {count}")

before, after = at("HEAD", "dune/features.json"), at("", "dune/features.json")
if "unmapped" in before and after.get("unmapped", 0) > before["unmapped"]:
    grew.append(f"dune/features.json: unmapped goes from {before['unmapped']} to {after['unmapped']}")

for path, keys in (("dune/layers.json", ["known"]), ("dune/dead.json", ["known", "kept"])):
    before, after = at("HEAD", path), at("", path)
    for key in keys:
        for each in sorted(set(after.get(key) or []) - set(before.get(key) or [])):
            grew.append(f"{path}: {key} gains {each}")

if not grew:
    sys.exit(0)

if os.environ.get("DUNE_FINDS_MORE"):
    print(f"baselines: {len(grew)} allowances rise; allowed because Dune finds more than it did.")
    sys.exit(0)

print(f"baselines: this commit lets more through than the last one, in {len(grew)} places:")
for each in grew[:20]:
    print(f"  {each}")
if len(grew) > 20:
    print(f"  ... and {len(grew) - 20} more")
print("Fix what the check found instead of accepting it. A baseline only rises when Dune itself")
print("finds more: a rule changed in this commit, or DUNE_FINDS_MORE=1 after an update to Dune.")
sys.exit(1)
PYTHON
