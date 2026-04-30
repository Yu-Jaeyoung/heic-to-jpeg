#!/usr/bin/env zsh
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  scripts/heic-to-jpeg.zsh [options] <file-or-folder>...

Options:
  -o, --output DIR      Write JPEG files into DIR instead of next to originals.
  -q, --quality 0-100   JPEG quality. Default: 90.
  -r, --recursive       Recursively scan folders.
  --replace             Remove the original HEIC/HEIF file after conversion.
  -h, --help            Show this help.

Examples:
  ./convert
  scripts/heic-to-jpeg.zsh ~/Downloads/IMG_0001.HEIC
  scripts/heic-to-jpeg.zsh -r -o ~/Pictures/JPEG ~/Downloads
EOF
}

fail() {
  printf 'heic-to-jpeg: %s\n' "$*" >&2
  exit 1
}

output_dir=""
quality=90
recursive=0
replace_original=0
inputs=()

while (($# > 0)); do
  case "$1" in
    -o|--output)
      (($# >= 2)) || fail "missing value for $1"
      output_dir="$2"
      shift 2
      ;;
    -q|--quality)
      (($# >= 2)) || fail "missing value for $1"
      quality="$2"
      shift 2
      ;;
    -r|--recursive)
      recursive=1
      shift
      ;;
    --replace)
      replace_original=1
      shift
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
      fail "unknown option: $1"
      ;;
    *)
      inputs+=("$1")
      shift
      ;;
  esac
done

[[ "$quality" == <0-100> ]] || fail "quality must be an integer from 0 to 100"
((${#inputs[@]} > 0)) || {
  usage >&2
  exit 2
}

command -v sips >/dev/null 2>&1 || fail "macOS sips command was not found"

if [[ -n "$output_dir" ]]; then
  mkdir -p "$output_dir"
fi

typeset -a files
files=()

add_file_if_heic() {
  local file="$1"
  local lower="${file:l}"
  if [[ "$lower" == *.heic || "$lower" == *.heif ]]; then
    files+=("$file")
  fi
}

for input in "${inputs[@]}"; do
  [[ -e "$input" ]] || fail "input does not exist: $input"

  if [[ -d "$input" ]]; then
    if ((recursive)); then
      while IFS= read -r -d '' file; do
        add_file_if_heic "$file"
      done < <(find "$input" -type f \( -iname '*.heic' -o -iname '*.heif' \) -print0)
    else
      for file in "$input"/*(.N); do
        add_file_if_heic "$file"
      done
    fi
  else
    add_file_if_heic "$input"
  fi
done

if ((${#files[@]} == 0)); then
  printf 'No HEIC/HEIF files found.\n'
  exit 0
fi

converted=0
skipped=0

for source in "${files[@]}"; do
  base="${source:t:r}.jpg"
  if [[ -n "$output_dir" ]]; then
    target="$output_dir/$base"
  else
    target="${source:h}/$base"
  fi

  if [[ -e "$target" ]]; then
    stem="${target:r}"
    index=1
    while [[ -e "${stem}-${index}.jpg" ]]; do
      ((index++))
    done
    target="${stem}-${index}.jpg"
  fi

  if sips -s format jpeg -s formatOptions "$quality" "$source" --out "$target" >/dev/null; then
    printf 'Converted: %s -> %s\n' "$source" "$target"
    ((++converted))
    if ((replace_original)); then
      rm "$source"
    fi
  else
    printf 'Failed: %s\n' "$source" >&2
    ((++skipped))
  fi
done

printf '\nDone. Converted %d file(s)' "$converted"
if ((skipped > 0)); then
  printf ', failed %d file(s)' "$skipped"
fi
printf '.\n'
