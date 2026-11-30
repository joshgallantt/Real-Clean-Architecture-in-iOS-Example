#!/bin/sh
# Stops a commit that changes more production code than anybody reads properly.
#
#   Scripts/change-size.sh                          fail if staged production changes pass the cap
#   ALLOW_LARGE_CHANGE=1 git commit ...             for the change that cannot be split
#
# Tests, test support, snapshots, manifests and test plans do not count: the cap is on what has
# to be understood, and those are read against the code they belong to.

cd "$(git rev-parse --show-toplevel)" || exit 1

CAP="${CHANGE_SIZE_CAP:-400}"

changed=$(git diff --cached --numstat -- '*.swift' \
    | grep -v -E '/Tests/|/TestSupport/|Package\.swift$' \
    | awk '{ total += $1 + $2 } END { print total + 0 }')

if [ "$changed" -le "$CAP" ]; then
    exit 0
fi

if [ -n "${ALLOW_LARGE_CHANGE:-}" ]; then
    echo "change-size: $changed production lines changed, over the cap of $CAP; allowed this once."
    exit 0
fi

echo "change-size: $changed production lines changed, over the cap of $CAP."
echo "Split it into commits that each do one thing, or set ALLOW_LARGE_CHANGE=1 if it cannot be split."
exit 1
