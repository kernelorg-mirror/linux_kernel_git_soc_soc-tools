#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
#
# Copyright (C) 2019 Stephen Rothwell <sfr@canb.auug.org.au>
# Copyright (C) 2019 Greg Kroah-Hartman <gregkh@linuxfoundation.org>
#
# Verify that the signed-off-by chain looks correct for a range of git commits.
#
# usage:
#	verify_signedoff.sh GIT_RANGE
#
# To test just the HEAD commit do:
#	verify_signedoff.sh HEAD^..HEAD
#
#
# Thanks to Stephen Rothwell <sfr@canb.auug.org.au> for the majority of this code
#

help()
{
	echo "error, git range not found"
	echo "usage:"
	echo "	$0 GIT_RANGE"
	exit 1
}

# check_commit_body_ends_with_sob <sha> <expected>
# - returns 0 if commit body ends exactly with tags or sob for <committer>
# - returns 1 otherwise
# Note that DRM and TIP are known not fail here because they tend to add various
# text after committer Signed-off-by.
check_commit_body_ends_with_sob()
{
	local c="$1"
	local expected="${2:-}"
	local body
	local found_sob=false

	if [ -z "$c" ] || [ -z "$expected" ]; then
		return 1
	fi

	body=$(git log -1 --format='%b' "$c") || return 1

	while IFS= read -r line; do
		if [[ "$line" =~ ^[[:space:]]*${expected}$ ]]; then
			found_sob=true
			continue
		fi
		if "$found_sob"; then
			test -n "$line" || continue
			# Ignore known tags, including any follow-up Signed-off-by, because the order of SoB
			# is checked in other place.
			if ! [[ "$line" =~ ^[[:space:]]*(Acked-by:|Cc:|Closes:|Datasheet:|Fixes:|Link:|Message-ID:|Patchwork:|Reported-by:|Reviewed-by:|Signed-off-by:|Suggested-by:|Tested-by:) ]]; then
				return 1
			fi
		fi
	done <<< "$body"

	return 0
}

verify_signedoff()
{
	git_range=$1
	error=false
	for c in $(git rev-list --no-merges "${git_range}"); do
		ae=$(git log -1 --format='%ae' "$c")
		aE=$(git log -1 --format='%aE' "$c")
		an=$(git log -1 --format='%an' "$c")
		aN=$(git log -1 --format='%aN' "$c")
		ce=$(git log -1 --format='%ce' "$c")
		cE=$(git log -1 --format='%cE' "$c")
		cn=$(git log -1 --format='%cn' "$c")
		cN=$(git log -1 --format='%cN' "$c")
		sob=$(git log -1 --format='%b' "$c" | grep -i '^[[:space:]]*Signed-off-by:')

		am=false
		cm=false
		trail=false
		grep -i -q "<$ae>" <<<"$sob" ||
			grep -i -q "<$aE>" <<<"$sob" ||
			grep -i -q ":[[:space:]]*${an}[[:space:]]*<" <<<"$sob" ||
			grep -i -q ":[[:space:]]*${aN}[[:space:]]*<" <<<"$sob" ||
			am=true
		grep -i -q "<$ce>" <<<"$sob" ||
			grep -i -q "<$cE>" <<<"$sob" ||
			grep -i -q ":[[:space:]]*${cn}[[:space:]]*<" <<<"$sob" ||
			grep -i -q ":[[:space:]]*${cN}[[:space:]]*<" <<<"$sob" ||
			cm=true

		check_commit_body_ends_with_sob "$c" "Signed-off-by: $cn <$ce>" ||
			check_commit_body_ends_with_sob "$c" "Signed-off-by: $cN <$cE>" ||
			trail=true

		if "$am" || "$cm"; then
			printf "Commit %s\n" "$(git show -s --abbrev-commit --abbrev=12 --pretty=format:"%h (\"%s\")%n" "${c}")"
			"$am" && printf "\tauthor Signed-off-by missing\n"
			"$cm" && printf "\tcommitter Signed-off-by missing\n"
			printf "\tauthor email:    %s\n" "$ae"
			printf "\tcommitter email: %s\n"  "$ce"
			readarray -t s <<< "${sob}"
			printf "\t%s\n" "${s[@]}"
			printf "\n"
			error=true
		fi

		if "$trail"; then
			printf "Commit %s\n" "$(git show -s --abbrev-commit --abbrev=12 --pretty=format:"%h (\"%s\")%n" "${c}")"
			"$trail" && printf "\tcommitter Signed-off-by not last part of commit message\n"
			printf "\tcommitter email: %s\n"  "$ce"
			error=true
		fi

	done
	if "$error"; then
		echo "Errors in tree with Signed-off-by, please fix!"
		exit 1
	fi
}

git_range=$1

if [ "${git_range}" == "" ] ; then
	help
fi

verify_signedoff "${git_range}"
exit 0
