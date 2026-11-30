#!/bin/sh
# Checks the architecture rules with keystone-swift.
#
#   Scripts/architecture.sh
#
# Says so, loudly, when keystone-swift cannot be found, and lets the commit through: a hook that
# cannot run must not be a reason nobody can commit, but nobody should think it ran.

cd "$(git rev-parse --show-toplevel)" || exit 1

if ! command -v keystone-swift >/dev/null 2>&1; then
    echo "architecture: keystone-swift is NOT on PATH, so the architecture was NOT checked."
    exit 0
fi

exec keystone-swift check --root . --no-colour
