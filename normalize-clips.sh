#!/usr/bin/env bash
set -euo pipefail

# Choix format final: 9:16 vertical ou 16:9 horizontal
VF=${VF:-"scale=720:1280:force_original_aspect_ratio=decrease,pad=720:1280:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30"}

norm () {
  in="$1"; out="$2"
  [[ ! -s "$in" ]] && { echo "SKIP (vide): $in"; return; }
  mkdir -p "$(dirname "$out")"
  ffmpeg -nostdin -hide_banner -y \
    -probesize 100M -analyzeduration 100M \
    -fflags +genpts+discardcorrupt -err_detect ignore_err \
    -i "$in" \
    -map 0:v:0? -map 0:a:0? -sn -dn \
    -map -0:v:m:codec=mjpeg -map -0:m:mimetype:image/jpeg \
    -fps_mode cfr -vf "$VF" -r 30 -g 90 -pix_fmt yuv420p \
    -c:v libx264 -preset veryfast -crf 18 \
    -c:a aac -ar 48000 -ac 2 -b:a 192k \
    -af "aresample=async=1:first_pts=0:min_hard_comp=0.100" \
    -movflags +faststart \
    "$out" < /dev/null
}

process_dir () {
  SRC="$1"; DST="$2"
  find "$SRC" -type f \( -iname '*.mp4' -o -iname '*.mov' -o -iname '*.mkv' -o -iname '*.webm' \) -print0 |
  while IFS= read -r -d '' f; do
    base=$(basename "$f")
    norm "$f" "$DST/$base"
  done
}

# Traite Instagram puis TikTok
process_dir "compil-insta"  "normalized/insta"
process_dir "compil-tiktok" "normalized/tiktok"

echo "Normalisation OK."
