#!/usr/bin/env bash
#
#    __                          __
#   / /____ ___ ____  ___  ___ _/ /       This script is provided to you by https://github.com/tegonal/scripts
#  / __/ -_) _ `/ _ \/ _ \/ _ `/ /        Copyright 2022 Tegonal Genossenschaft <info@tegonal.com>
#  \__/\__/\_, /\___/_//_/\_,_/_/         It is licensed under Apache License 2.0
#         /___/                           Please report bugs and contribute back your improvements
#
#                                         Version: v6.1.0-SNAPSHOT
###################################
set -euo pipefail
shopt -s inherit_errexit || { echo >&2 "ERROR: inherit_errexit requires bash version >=4.4" && exit 1; }
unset CDPATH

if ! [[ -v scriptsDir ]]; then
	scriptsDir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" >/dev/null && pwd 2>/dev/null)"
	readonly scriptsDir
	source "$scriptsDir/dirs.source.sh"
fi
sourceOnce "$dir_of_tegonal_scripts/utility/cleanups.sh"
sourceOnce "$dir_of_tegonal_scripts/utility/replace-help-snippet.sh"
sourceOnce "$dir_of_tegonal_scripts/utility/update-bash-docu.sh"
sourceOnce "$scriptsDir/run-shfmt.sh"

function cleanupOnPushToMain() {
	removeUnusedSignatures "$projectDir" || return $?

	customRunShfmt || die "was not able to format"

	local script
	find "$dir_of_tegonal_scripts" -name "*.sh" \
		-not -name "*.doc.sh" \
		-not -name "*.source.sh" \
		-print0 |
		while read -r -d $'\0' script; do
			local relative
			relative="$(realpath --relative-to="$projectDir" "$script")" || return $?
			local id="${relative:4:-3}"
			updateBashDocumentation "$script" "${id////-}" . README.md || return $?
		done || die "updating bash documentation failed, see above"

	local -ra scriptsWithHelp=(
		'ci/jelastic/deploy'
		'releasing/pre-release-checks-git'
		'releasing/prepare-files-next-dev-cycle-template'
		'releasing/prepare-next-dev-cycle-template'
		'releasing/release-files-template'
		'releasing/release-template'
		'releasing/sneak-peek-banner'
		'releasing/toggle-sections'
		'releasing/update-ref-in-repo-urls'
		'releasing/update-version-common-steps'
		'releasing/update-version-issue-templates'
		'releasing/update-version-README'
		'releasing/update-version-scripts'
	)

	for script in "${scriptsWithHelp[@]}"; do
		replaceHelpSnippet "$dir_of_tegonal_scripts/$script.sh" "${script////-}-help" . README.md || return $?
	done || die "updating help snippets in README.md failed, see above"

	logSuccess "Updating bash docu and README completed"
}

${__SOURCED__:+return}
cleanupOnPushToMain "$@"
