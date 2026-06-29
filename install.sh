#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Krzysztof Kozlowski <krzk@kernel.org>
#

set -eE

die() {
	echo "Fail: $1"
	exit 1
}

SELF_DIR="$(dirname "${BASH_SOURCE[0]}")"

HOOKS="$(git rev-parse --git-dir)/hooks"

test -f "$HOOKS/post-commit" && die "Hooks exist, run rm -f $HOOKS/post-commit $HOOKS/post-applypatch $HOOKS/post-merge"
test -f "$HOOKS/post-applypatch" && die "Hooks exist, run rm -f $HOOKS/post-commit $HOOKS/post-applypatch $HOOKS/post-merge"
test -f "$HOOKS/post-merge" && die "Hooks exist, run rm -f $HOOKS/post-commit $HOOKS/post-applypatch $HOOKS/post-merge"

# Sanity check:
LINUS_URL="$(git remote get-url linus)"
test -n "$LINUS_URL" || die "No 'linus' remote? Or not running in soc Linux kernel repo?"

if [[ "$LINUS_URL" != *"kernel.org/pub/scm/linux/kernel/git/torvalds"* ]]; then
	die "'linus' remote points somewhere else or not running in soc Linux kernel repo?"
fi

mkdir -p "$HOOKS"

sed -e "s+__REPLACE__TOOLS__+${SELF_DIR}/+" "${SELF_DIR}/git-hooks-post-commit" > "$HOOKS/post-commit"
sed -e "s+__REPLACE__TOOLS__+${SELF_DIR}/+" "${SELF_DIR}/git-hooks-post-commit" > "$HOOKS/post-applypatch"
sed -e "s+__REPLACE__TOOLS__+${SELF_DIR}/+" "${SELF_DIR}/git-hooks-post-merge" > "$HOOKS/post-merge"

chmod a+x "$HOOKS/post-commit" "$HOOKS/post-applypatch" "$HOOKS/post-merge"

echo "Hooks installed from ${SELF_DIR}"
