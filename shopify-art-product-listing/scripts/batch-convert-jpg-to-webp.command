#!/bin/zsh
# Double-click launcher for macOS users.

set -euo pipefail

# Finder launches .command files in a disposable Terminal window.  Keep that
# window open on both success and failure so a missing encoder or a cancelled
# folder picker does not look like "nothing happened".
TRAPEXIT() {
  local exit_code=$?
  print
  if (( exit_code != 0 )); then
    print -u2 "Conversion stopped (exit code ${exit_code})."
    print -u2 "If the message above says cwebp is missing, install the WebP encoder with: brew install webp"
  fi
  read -r "?Press Return to close this window."
}

script_dir="${0:A:h}"
source_dir="$(osascript -e 'POSIX path of (choose folder with prompt "Choose the source root folder containing JPG subfolders")')"
output_dir="$(osascript -e 'POSIX path of (choose folder with prompt "Choose the destination root folder for WebP subfolders")')"

"$script_dir/batch-convert-jpg-to-webp.sh" --source "$source_dir" --output "$output_dir"
