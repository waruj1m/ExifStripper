#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  strip-photo-metadata [-o OUTPUT_DIR] FILE_OR_DIR [...]

Creates metadata-stripped copies of photos. Originals are not modified.

Examples:
  strip-photo-metadata ~/Desktop/photo.jpg
  strip-photo-metadata -o ~/Desktop/clean ~/Pictures/ToPost

Notes:
  - Handles jpg, jpeg, png, heic, heif, tiff, and webp files.
  - HEIC/HEIF inputs are exported as JPG for broad upload compatibility.
USAGE
}

output_dir="$HOME/Downloads/metadata-stripped"
inputs=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    -o|--output)
      [[ $# -ge 2 ]] || { echo "Missing value for $1" >&2; exit 2; }
      output_dir="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      inputs+=("$@")
      break
      ;;
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      inputs+=("$1")
      shift
      ;;
  esac
done

if [[ ${#inputs[@]} -eq 0 ]]; then
  usage >&2
  exit 2
fi

if ! command -v magick >/dev/null 2>&1; then
  echo "ImageMagick is required. Install it with your system package manager." >&2
  exit 1
fi

mkdir -p "$output_dir"

typeset -a files
files=()

for input in "${inputs[@]}"; do
  expanded="${input/#\~/$HOME}"
  if [[ -d "$expanded" ]]; then
    while IFS= read -r -d '' file; do
      files+=("$file")
    done < <(find "$expanded" -type f \( \
      -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o \
      -iname '*.heic' -o -iname '*.heif' -o -iname '*.tif' -o \
      -iname '*.tiff' -o -iname '*.webp' \
    \) -print0)
  elif [[ -f "$expanded" ]]; then
    files+=("$expanded")
  else
    echo "Skipping missing path: $input" >&2
  fi
done

if [[ ${#files[@]} -eq 0 ]]; then
  echo "No supported image files found." >&2
  exit 1
fi

count=0
for file in "${files[@]}"; do
  filename="$(basename -- "$file")"
  base="${filename%.*}"
  ext="${filename##*.}"
  ext="${ext,,}"

  case "$ext" in
    heic|heif)
      out="$output_dir/${base}_clean.jpg"
      magick "$file" -auto-orient -strip -quality 92 "$out"
      ;;
    jpg|jpeg)
      out="$output_dir/${base}_clean.jpg"
      magick "$file" -auto-orient -strip -quality 92 "$out"
      ;;
    png)
      out="$output_dir/${base}_clean.png"
      magick "$file" -auto-orient -strip "$out"
      ;;
    tif|tiff)
      out="$output_dir/${base}_clean.tif"
      magick "$file" -auto-orient -strip "$out"
      ;;
    webp)
      out="$output_dir/${base}_clean.webp"
      magick "$file" -auto-orient -strip -quality 92 "$out"
      ;;
    *)
      echo "Skipping unsupported file: $file" >&2
      continue
      ;;
  esac

  count=$((count + 1))
  printf 'Cleaned: %s\n' "$out"
done

printf '\nCreated %d clean file(s) in: %s\n' "$count" "$output_dir"
