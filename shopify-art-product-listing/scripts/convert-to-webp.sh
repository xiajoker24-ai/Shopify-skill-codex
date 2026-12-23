#!/bin/zsh
# Convert one local image to a WebP under a requested byte limit without AI/LLM use.

set -euo pipefail

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  print "Usage: $0 <input-image> <output.webp> [max-bytes] [max-width]"
  print "Requires: cwebp (from PATH or this project's .tools/webp/bin directory)"
  exit 0
fi

if (( $# < 2 || $# > 4 )); then
  print -u2 "Usage: $0 <input-image> <output.webp> [max-bytes] [max-width]"
  exit 64
fi

input_path="$1"
output_path="$2"
max_bytes="${3:-358400}"
max_width="${4:-1200}"

# Prefer a system installation, but allow this workflow to carry its own
# official WebP utility so Finder-launched .command files work without
# changing the user's shell PATH.
script_dir="${0:A:h}"
project_cwebp="${script_dir}/bin/cwebp"
if command -v cwebp >/dev/null 2>&1; then
  encoder="$(command -v cwebp)"
elif [[ -x "$project_cwebp" ]]; then
  encoder="$project_cwebp"
else
  print -u2 "cwebp is required but was not found in PATH or at: $project_cwebp"
  print -u2 "Install it with 'brew install webp', or restore the workflow's bin/cwebp file."
  exit 69
fi

if [[ ! -f "$input_path" ]]; then
  print -u2 "Input image not found: $input_path"
  exit 66
fi

if [[ "${output_path:e:l}" != "webp" ]]; then
  print -u2 "Output filename must end in .webp: $output_path"
  exit 64
fi

mkdir -p "${output_path:h}"

for quality in 78 70 62 54 46; do
  "$encoder" -quiet -q "$quality" -resize "$max_width" 0 "$input_path" -o "$output_path"
  output_bytes="$(stat -f '%z' "$output_path")"
  if (( output_bytes <= max_bytes )); then
    print "Created $output_path (${output_bytes} bytes, quality ${quality})"
    exit 0
  fi
done

rm -f "$output_path"
print -u2 "Could not reach ${max_bytes} bytes. Retry with a smaller max-width."
exit 65
