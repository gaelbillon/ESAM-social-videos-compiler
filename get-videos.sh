#!/usr/bin/env bash
set -euo pipefail

# Usage: ./get-videos.sh urls.txt [dossier_sortie]
INPUT="${1:-urls.txt}"
OUTDIR="${2:-downloads}"
FORMAT=${FORMAT:-'bv*+ba/b'}   # meilleure vidéo + meilleur audio, sinon meilleure piste unique
EXT=${EXT:-mp4}                # format final forcé

# Vérifs dépendances
command -v yt-dlp >/dev/null 2>&1 || { echo "Erreur: yt-dlp introuvable"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "Erreur: ffmpeg introuvable"; exit 1; }

# Vérif fichier liste
[[ -f "$INPUT" ]] || { echo "Erreur: fichier '$INPUT' introuvable"; exit 1; }

mkdir -p "$OUTDIR"

yt-dlp \
  --ignore-errors \
  --continue \
  --no-overwrites \
  --concurrent-fragments 8 \
  -f "$FORMAT" \
  --merge-output-format "$EXT" \
  --embed-metadata \
  --embed-thumbnail \
  --download-archive "$OUTDIR/.archive.txt" \
  -o "$OUTDIR/%(upload_date>%Y-%m-%d)s_%(uploader)s_%(title).80U.%(ext)s" \
  --batch-file "$INPUT"

echo "Terminé. Fichiers dans: $OUTDIR"
