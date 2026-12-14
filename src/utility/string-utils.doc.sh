#!/usr/bin/env bash
set -euo pipefail
shopt -s inherit_errexit || { echo >&2 "ERROR: inherit_errexit requires bash version >=4.4" && exit 1; }
# Assumes tegonal's scripts were fetched with gt - adjust location accordingly
dir_of_tegonal_scripts="$(cd -- "$(dirname -- "${BASH_SOURCE[0]:-$0}")" >/dev/null && pwd 2>/dev/null)/../lib/tegonal-scripts/src"
source "$dir_of_tegonal_scripts/setup_tegonal_scripts.sh" "$dir_of_tegonal_scripts"

sourceOnce "$dir_of_tegonal_scripts/utility/string-utils.sh"

# will output v4\.2\.0
escapeRegex "v4.2.0"

# Useful with grep -E, which does not support \Q...\E for quoting literal strings:
# escapes to tegonal\+
pattern=$(escapeRegex "tegonal+")
grep -E "$pattern"
