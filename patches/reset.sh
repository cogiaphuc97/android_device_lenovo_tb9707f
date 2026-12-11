#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Undo the TB-9707F patches so that repo sync can update the projects.
# Run before every repo sync; run apply.sh after it.
# Usage: device/lenovo/tb9707f/patches/reset.sh   (from the source root)
# The project list is read from apply.sh, so the two never drift apart.
set -euo pipefail

patches=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
top=${ANDROID_BUILD_TOP:-$(pwd)}
mapfile -t projects < <(sed -n '/^projects=(/,/^)/{/^[[:space:]]/p}' "$patches/apply.sh" | tr -d '[:blank:]')

for project in "${projects[@]}"; do
	if [ -d "$top/$project/.git" ] || [ -f "$top/$project/.git" ]; then
		git -C "$top/$project" checkout -q .
		git -C "$top/$project" clean -qfd
		printf 'reset: %s\n' "$project"
	else
		printf 'missing (not synced yet): %s\n' "$project"
	fi
done
