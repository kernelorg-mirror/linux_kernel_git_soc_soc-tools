#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Krzysztof Kozlowski <krzk@kernel.org>
#
# Various sanity non-critical checks

BASE="master"

help()
{
	echo "usage:"
	echo "	$0 <commit1> <commit2>"
	exit 1
}

verify_base()
{
	git_p1=$1
	git_p2=$2

	test -n "$git_p1" || exit 1
	test -n "$git_p2" || exit 1

	# Find the common base commit between the current branch (HEAD^1) and the merged branch (HEAD^2)
	merge_base=$(git merge-base "$git_p1" "$git_p2")
	# Get the commit hash of the expected ref
	if ! expected_commit=$(git rev-parse "$BASE" 2>/dev/null); then
		echo "FAIL: Cannot parse common base"
		exit 1
	fi
	test "$merge_base" = "$expected_commit" && return 0

	# Check if expected base is ancestor of found merge base. If yes, then merged pull is on top
	# of something previously merged.
	if git merge-base --is-ancestor "$BASE" "$merge_base"; then
		return 0
	fi

	echo "FAIL: Common base $(git describe "$merge_base") ($merge_base) does not match $BASE ($(git describe "$expected_commit"))"
	exit 1
}

git_p1=$1
git_p2=$2

if [ "${git_p1}" == "" ] || [ "${git_p2}" == "" ] ; then
	help
fi

verify_base "$git_p1" "$git_p2"

exit 0
