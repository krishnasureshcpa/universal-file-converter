#!/usr/bin/env bash
set -euo pipefail

kind="${1:-all}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out_dir="$root/out"
mkdir -p "$out_dir"

need_ffmpeg() {
  command -v ffmpeg >/dev/null 2>&1 || {
    echo "ffmpeg is required for fallback rendering."
    exit 1
  }
}

render_one() {
  local name="$1" title="$2" subtitle="$3" cta="$4" size="$5" duration="$6"
  local output="$out_dir/universal-file-converter-${name}.mp4"
  echo "Rendering fallback $name video: $output"
  ffmpeg -hide_banner -loglevel error -y \
    -f lavfi -i "color=c=0x101418:s=${size}:d=${duration}:r=30" \
    -vf "drawtext=font='Arial':text='${title}':fontcolor=white:fontsize=62:x=80:y=110,drawtext=font='Arial':text='${subtitle}':fontcolor=0xaebbc4:fontsize=34:x=80:y=220,drawtext=font='Arial':text='videos-to-mp4 ~/Downloads':fontcolor=0x42d392:fontsize=42:x=80:y=380,drawtext=font='Arial':text='Scan  Select  Convert  Verify  Backup':fontcolor=0x56a8ff:fontsize=34:x=80:y=470,drawtext=font='Arial':text='${cta}':fontcolor=white:fontsize=38:x=80:y=h-150" \
    -pix_fmt yuv420p -c:v libx264 -movflags +faststart "$output"
  ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$output" >/dev/null
}

need_ffmpeg

case "$kind" in
  howto)
    render_one "howto" "Universal File Converter" "A verified terminal workflow for existing files." "Install once. Convert safely whenever files arrive." "1920x1080" 18
    ;;
  marketing)
    render_one "marketing" "One command for messy downloads" "Normalize videos, images, and audio without guessing." "A safer conversion workflow for real file libraries." "1920x1080" 15
    ;;
  ad)
    render_one "ad" "Downloads folder chaos?" "Turn existing videos into MP4 with verification." "Run videos-to-mp4 today." "1080x1080" 10
    ;;
  all)
    "$0" howto
    "$0" marketing
    "$0" ad
    ;;
  *)
    echo "Usage: $0 [howto|marketing|ad|all]"
    exit 2
    ;;
esac
