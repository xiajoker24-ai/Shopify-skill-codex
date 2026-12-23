#!/bin/zsh
# Batch-convert JPGs in each direct child folder, preserving that folder layout.

set -euo pipefail
setopt extended_glob null_glob numeric_glob_sort

usage() {
  print "Usage: $0 --source <source-root> --output <webp-root> [--overwrite] [--max-bytes <bytes>] [--max-width <pixels>]"
  print "       $0  # prompts for source and output folders"
  print "Converts .jpg/.JPG files in each direct child folder and preserves the child-folder name."
  print "Example: oil-paintings/01/1.jpg -> ready-to-list/01/1.webp"
  print "Files deeper than one child folder are ignored."
}

source_dir=""
output_dir=""
overwrite=false
max_bytes=358400
max_width=1200

while (( $# > 0 )); do
  case "$1" in
    --source) source_dir="${2:-}"; shift 2 ;;
    --output) output_dir="${2:-}"; shift 2 ;;
    --overwrite) overwrite=true; shift ;;
    --max-bytes) max_bytes="${2:-}"; shift 2 ;;
    --max-width) max_width="${2:-}"; shift 2 ;;
    --help|-h) usage; exit 0 ;;
    *) print -u2 "Unknown option: $1"; usage; exit 64 ;;
  esac
done

if [[ -z "$source_dir" && -z "$output_dir" ]]; then
  print "JPG to WebP folder-preserving batch converter"
  vared -p "Source root folder (for example, oil-paintings): " source_dir
  vared -p "Output root folder (for example, ready-to-list): " output_dir
elif [[ -z "$source_dir" || -z "$output_dir" ]]; then
  print -u2 "Both --source and --output are required."
  usage
  exit 64
fi

if [[ ! -d "$source_dir" ]]; then
  print -u2 "Source folder not found: $source_dir"
  exit 66
fi

mkdir -p "$output_dir"
if [[ ! -d "$output_dir" ]]; then
  print -u2 "Could not create output folder: $output_dir"
  exit 73
fi

script_dir="${0:A:h}"
converter="$script_dir/convert-to-webp.sh"
if [[ ! -x "$converter" ]]; then
  print -u2 "Converter script is unavailable: $converter"
  exit 69
fi

typeset -a source_folders jpg_files output_paths
source_folders=( "$source_dir"/*(/N) )
if (( ${#source_folders} == 0 )); then
  print -u2 "No child folders found in: $source_dir"
  exit 0
fi

for source_folder in "${source_folders[@]}"; do
  child_jpg_files=( "$source_folder"/(#i)*.jpg(.N) )
  for input_path in "${child_jpg_files[@]}"; do
    jpg_files+=( "$input_path" )
    output_paths+=( "$output_dir/${source_folder:t}/${input_path:t:r}.webp" )
  done
done

if (( ${#jpg_files} == 0 )); then
  print -u2 "No .jpg or .JPG files found in direct child folders of: $source_dir"
  exit 0
fi

print "Found ${#jpg_files} JPG file(s) in ${#source_folders} child folder(s)."
print "Converting in natural folder and filename order while preserving the folder layout..."

integer index=0 converted=0 skipped=0 failed=0
for input_path in "${jpg_files[@]}"; do
  (( ++index ))
  output_path="${output_paths[index]}"
  mkdir -p "${output_path:h}"

  if [[ -e "$output_path" && "$overwrite" != true ]]; then
    print "[$index/${#jpg_files}] Skipped existing file: ${output_path#$output_dir/}"
    (( ++skipped ))
    continue
  fi

  print "[$index/${#jpg_files}] ${input_path#$source_dir/} -> ${output_path#$output_dir/}"
  if "$converter" "$input_path" "$output_path" "$max_bytes" "$max_width"; then
    (( ++converted ))
  else
    print -u2 "[$index/${#jpg_files}] Failed: ${input_path#$source_dir/}"
    (( ++failed ))
  fi
done

print "Finished: $converted converted, $skipped skipped, $failed failed."
print "The .webp names are staging names only; the Shopify workflow will identify each image and assign its final content-based filename before upload."

(( failed == 0 ))
