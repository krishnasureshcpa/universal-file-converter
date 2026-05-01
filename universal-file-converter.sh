#!/usr/bin/env bash
set -u

SCRIPT_NAME="$(basename "$0")"
MODE="${FILE_CONVERTER_MODE:-}"
TARGET_DIR="."
RECURSIVE=0
ASSUME_ALL=0
REPLACE=0
DRY_RUN=0
YES=0

VIDEO_EXTS="mov mkv avi webm m4v flv wmv mpg mpeg mts m2ts 3gp ogv ts"
IMAGE_EXTS="jpg jpeg heic heif webp gif bmp tiff tif svg avif ico"
AUDIO_EXTS="wav aiff aif flac m4a ogg opus wma aac caf"

usage() {
  cat <<'EOF'
Universal File Converter

Commands:
  videos-to-mp4 [directory] [--recursive] [--all] [--replace] [--dry-run]
  images-to-png [directory] [--recursive] [--all] [--replace] [--dry-run]
  audio-to-mp3  [directory] [--recursive] [--all] [--replace] [--dry-run]
  files-to-format --type video --target mp4 [directory]

Selection:
  The command lists eligible files grouped by creation date, then prompts:
    a          convert all shown files
    1,3,5-8    convert selected files
    q          quit

Safety:
  Originals are kept by default.
  --replace moves originals to .conversion-backups only after output verifies.
  Failed conversions remove the incomplete output and keep/revert the original.

Verification:
  Video: ffprobe confirms duration and a video stream without playing the file.
  Image: ImageMagick or sips confirms dimensions.
  Audio: ffprobe confirms duration and an audio stream.
EOF
}

log() { printf '%s\n' "$*"; }
err() { printf 'Error: %s\n' "$*" >&2; }

have() { command -v "$1" >/dev/null 2>&1; }

detect_mode() {
  if [ -n "$MODE" ]; then return; fi
  case "$SCRIPT_NAME" in
    videos-to-mp4) MODE="video:mp4" ;;
    images-to-png) MODE="image:png" ;;
    audio-to-mp3) MODE="audio:mp3" ;;
    files-to-format|universal-file-converter.sh) MODE="" ;;
    *) MODE="" ;;
  esac
}

parse_args() {
  detect_mode
  local type="" target=""
  while [ "$#" -gt 0 ]; do
    case "$1" in
      -h|--help) usage; exit 0 ;;
      -r|--recursive) RECURSIVE=1 ;;
      -a|--all) ASSUME_ALL=1 ;;
      -y|--yes) YES=1; ASSUME_ALL=1 ;;
      --replace) REPLACE=1 ;;
      --dry-run) DRY_RUN=1 ;;
      --type) shift; type="${1:-}" ;;
      --target) shift; target="${1:-}" ;;
      --mode) shift; MODE="${1:-}" ;;
      --*) err "Unknown option: $1"; usage; exit 2 ;;
      *) TARGET_DIR="$1" ;;
    esac
    shift || true
  done
  if [ -z "$MODE" ] && [ -n "$type" ] && [ -n "$target" ]; then
    MODE="$type:$target"
  fi
  if [ -z "$MODE" ]; then
    err "No conversion mode selected."
    usage
    exit 2
  fi
}

mode_class() { printf '%s' "${MODE%%:*}"; }
mode_target() { printf '%s' "${MODE##*:}"; }

extension_of() {
  local base ext
  base="$(basename "$1")"
  ext="${base##*.}"
  [ "$ext" = "$base" ] && printf '' || printf '%s' "$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"
}

is_in_list() {
  local needle="$1" item
  shift
  for item in "$@"; do
    [ "$needle" = "$item" ] && return 0
  done
  return 1
}

eligible_ext() {
  local ext="$1" class="$2" target="$3"
  [ -z "$ext" ] && return 1
  [ "$ext" = "$target" ] && return 1
  case "$class" in
    video) is_in_list "$ext" $VIDEO_EXTS ;;
    image) is_in_list "$ext" $IMAGE_EXTS ;;
    audio) is_in_list "$ext" $AUDIO_EXTS ;;
    *) return 1 ;;
  esac
}

find_files() {
  local class target find_depth
  class="$(mode_class)"
  target="$(mode_target)"
  find_depth=()
  [ "$RECURSIVE" -eq 0 ] && find_depth=(-maxdepth 1)
  find "$TARGET_DIR" "${find_depth[@]}" -type f -print 2>/dev/null | while IFS= read -r file; do
    ext="$(extension_of "$file")"
    eligible_ext "$ext" "$class" "$target" && printf '%s\n' "$file"
  done
}

created_epoch() {
  local value
  value="$(stat -f '%B' "$1" 2>/dev/null || true)"
  if [ -z "$value" ] || [ "$value" = "0" ]; then
    value="$(stat -f '%m' "$1" 2>/dev/null || stat -c '%Y' "$1" 2>/dev/null || printf '0')"
  fi
  printf '%s' "$value"
}

date_label() {
  local epoch="$1"
  date -r "$epoch" '+%A, %Y-%m-%d' 2>/dev/null || date -d "@$epoch" '+%A, %Y-%m-%d' 2>/dev/null || printf 'Unknown date'
}

period_label() {
  local epoch now age_days
  now="$(date '+%s')"
  age_days=$(( (now - epoch) / 86400 ))
  if [ "$age_days" -eq 0 ]; then
    printf 'today'
  elif [ "$age_days" -eq 1 ]; then
    printf 'yesterday'
  elif [ "$age_days" -lt 7 ]; then
    printf 'last %s days' "$age_days"
  elif [ "$age_days" -lt 31 ]; then
    printf 'last %s weeks' "$(( (age_days + 6) / 7 ))"
  elif [ "$age_days" -lt 365 ]; then
    printf 'last %s months' "$(( (age_days + 30) / 31 ))"
  else
    printf 'older than 1 year'
  fi
}

unique_output_path() {
  local input="$1" target="$2" dir stem candidate i
  dir="$(dirname "$input")"
  stem="$(basename "$input")"
  stem="${stem%.*}"
  candidate="$dir/$stem.$target"
  i=1
  while [ -e "$candidate" ]; do
    candidate="$dir/$stem.converted-$i.$target"
    i=$((i + 1))
  done
  printf '%s' "$candidate"
}

verify_video() {
  local file="$1" duration streams
  have ffprobe || return 1
  duration="$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$file" 2>/dev/null || true)"
  streams="$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_type -of csv=p=0 "$file" 2>/dev/null || true)"
  [ -n "$duration" ] && awk "BEGIN { exit !($duration > 0) }" && [ "$streams" = "video" ]
}

verify_audio() {
  local file="$1" duration streams
  have ffprobe || return 1
  duration="$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$file" 2>/dev/null || true)"
  streams="$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_type -of csv=p=0 "$file" 2>/dev/null || true)"
  [ -n "$duration" ] && awk "BEGIN { exit !($duration > 0) }" && [ "$streams" = "audio" ]
}

verify_image() {
  local file="$1" dims width height
  if have magick; then
    dims="$(magick identify -format '%w %h' "$file" 2>/dev/null || true)"
    set -- $dims
    width="${1:-0}"
    height="${2:-0}"
    [ "$width" -gt 0 ] 2>/dev/null && [ "$height" -gt 0 ] 2>/dev/null
    return
  fi
  dims="$(sips -g pixelWidth -g pixelHeight "$file" 2>/dev/null || true)"
  printf '%s\n' "$dims" | grep -q 'pixelWidth: [1-9]' && printf '%s\n' "$dims" | grep -q 'pixelHeight: [1-9]'
}

convert_one() {
  local input="$1" class target output tmp backup_dir backup_base backup_path
  class="$(mode_class)"
  target="$(mode_target)"
  output="$(unique_output_path "$input" "$target")"
  tmp="$output.tmp.$$.$target"

  log "Converting: $input"
  log "Output:     $output"

  if [ "$DRY_RUN" -eq 1 ]; then
    log "Dry run: skipped"
    return 0
  fi

  case "$class:$target" in
    video:mp4)
      have ffmpeg || { err "ffmpeg is required for video conversion."; return 1; }
      ffmpeg -hide_banner -loglevel error -y -i "$input" -map 0:v:0 -map 0:a? \
        -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
        -c:a aac -b:a 192k -movflags +faststart "$tmp" || {
          err "ffmpeg conversion failed: $input"
          rm -f "$tmp"
          return 1
        }
      verify_video "$tmp" || { err "Output failed video integrity check: $tmp"; rm -f "$tmp"; return 1; }
      ;;
    image:png)
      if have magick; then
        magick "$input" "$tmp" || { err "Image conversion failed: $input"; rm -f "$tmp"; return 1; }
      elif have sips; then
        sips -s format png "$input" --out "$tmp" >/dev/null || { err "Image conversion failed: $input"; rm -f "$tmp"; return 1; }
      else
        err "ImageMagick or sips is required for image conversion."
        return 1
      fi
      verify_image "$tmp" || { err "Output failed image integrity check: $tmp"; rm -f "$tmp"; return 1; }
      ;;
    audio:mp3)
      have ffmpeg || { err "ffmpeg is required for audio conversion."; return 1; }
      ffmpeg -hide_banner -loglevel error -y -i "$input" -vn -codec:a libmp3lame -q:a 2 "$tmp" || {
        err "Audio conversion failed: $input"
        rm -f "$tmp"
        return 1
      }
      verify_audio "$tmp" || { err "Output failed audio integrity check: $tmp"; rm -f "$tmp"; return 1; }
      ;;
    *)
      err "Unsupported mode: $class:$target"
      rm -f "$tmp"
      return 1
      ;;
  esac

  mv "$tmp" "$output"

  if [ "$REPLACE" -eq 1 ]; then
    backup_dir="$(dirname "$input")/.conversion-backups"
    mkdir -p "$backup_dir"
    backup_base="$(basename "$input").$(date '+%Y%m%d-%H%M%S').bak"
    backup_path="$backup_dir/$backup_base"
    mv "$input" "$backup_path" || {
      err "Could not move original to backup. Keeping converted output at: $output"
      return 1
    }
    log "Original moved to backup: $backup_path"
  fi

  log "Verified OK"
  return 0
}

show_candidates() {
  local list_file="$1" current_group="" i=0 file epoch label period size
  while IFS= read -r file; do
    i=$((i + 1))
    epoch="$(created_epoch "$file")"
    label="$(date_label "$epoch")"
    period="$(period_label "$epoch")"
    if [ "$label" != "$current_group" ]; then
      current_group="$label"
      printf '\n%s (%s)\n' "$label" "$period"
    fi
    size="$(du -h "$file" 2>/dev/null | awk '{print $1}')"
    printf '  %3d. [%s] %s\n' "$i" "${size:-?}" "$file"
  done < "$list_file"
}

line_at() {
  sed -n "${1}p" "$2"
}

expand_selection() {
  local spec="$1" max="$2" part start end n
  printf '%s' "$spec" | tr ',' '\n' | while IFS= read -r part; do
    case "$part" in
      *-*)
        start="${part%-*}"
        end="${part#*-}"
        [ "$start" -gt 0 ] 2>/dev/null || continue
        [ "$end" -le "$max" ] 2>/dev/null || end="$max"
        n="$start"
        while [ "$n" -le "$end" ]; do
          printf '%s\n' "$n"
          n=$((n + 1))
        done
        ;;
      *)
        [ "$part" -gt 0 ] 2>/dev/null && [ "$part" -le "$max" ] 2>/dev/null && printf '%s\n' "$part"
        ;;
    esac
  done | awk '!seen[$0]++'
}

main() {
  parse_args "$@"
  if [ ! -d "$TARGET_DIR" ]; then
    err "Directory not found: $TARGET_DIR"
    exit 1
  fi

  local tmp_list count selection selected_file n ok fail
  tmp_list="$(mktemp -t universal-file-converter.XXXXXX)"
  trap 'rm -f "$tmp_list"' EXIT

  find_files | while IFS= read -r file; do
    epoch="$(created_epoch "$file")"
    printf '%s\t%s\n' "$epoch" "$file"
  done | sort -rn | cut -f2- > "$tmp_list"

  count="$(wc -l < "$tmp_list" | tr -d ' ')"
  if [ "$count" -eq 0 ]; then
    log "No eligible files found for mode $(mode_class):$(mode_target) in $TARGET_DIR"
    exit 0
  fi

  log "Eligible files for $(mode_class):$(mode_target) in $TARGET_DIR"
  show_candidates "$tmp_list"
  printf '\n'

  if [ "$ASSUME_ALL" -eq 1 ]; then
    selection="a"
  else
    printf 'Convert all, selected, or quit? [a / 1,3,5-8 / q]: '
    IFS= read -r selection
  fi

  case "$selection" in
    a|A|all|ALL)
      selected="$(seq 1 "$count")"
      ;;
    q|Q|quit|QUIT|'')
      log "No files converted."
      exit 0
      ;;
    *)
      selected="$(expand_selection "$selection" "$count")"
      [ -n "$selected" ] || { err "No valid selection."; exit 2; }
      ;;
  esac

  ok=0
  fail=0
  printf '%s\n' "$selected" | while IFS= read -r n; do
    selected_file="$(line_at "$n" "$tmp_list")"
    if convert_one "$selected_file"; then
      ok=$((ok + 1))
    else
      fail=$((fail + 1))
    fi
    printf '\n'
  done

  log "Done."
}

main "$@"
