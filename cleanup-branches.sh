#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Krzysztof Kozlowski <krzk@kernel.org>
#

# Don't touch these
TOPLEVEL="soc/arm soc/dt soc/drivers soc/defconfig soc/late arm/fixes for-next"

cleanup_gone_remotes() {
	local branch upstream current_branch

	current_branch=$(git rev-parse --abbrev-ref HEAD) || return 1

	while IFS=' ' read -r branch upstream; do
		[ -z "$branch" ] && continue

		case " $TOPLEVEL " in
		*" $branch "*)
			continue
			;;
		esac

		[ "$branch" = "$current_branch" ] && continue
		[ -z "$upstream" ] && continue

		if ! git show-ref --verify --quiet "refs/remotes/$upstream"; then
			echo "Removing local branch '$branch' ($(git rev-parse "$branch")) because remote '$upstream' is gone."
			git branch -D "$branch"
		fi
	done < <(git for-each-ref --format='%(refname:short) %(upstream:short)' refs/heads)
}

cleanup_gone_remotes
