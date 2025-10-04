#!/usr/bin/env bash
set -euo pipefail

# Ce script concatène les vidéos normalisées d’Instagram puis de TikTok
# Il suppose que les dossiers normalized/insta et normalized/tiktok existent
# et contiennent uniquement des .mp4 propres et homogènes.

LIST="/tmp/concat_ffmpeg.txt"

# Générer la liste concat proprement avec Python pour gérer les apostrophes, espaces, etc.
python3 - <<'PY'
import os, pathlib
roots = ["normalized/insta", "normalized/tiktok"]  # ordre: Insta puis TikTok
def esc(p): return "file '" + p.replace("'", r"'\''") + "'\n"
with open("/tmp/concat_ffmpeg.txt","w",encoding="utf-8") as f:
    for root in roots:
        rootp = pathlib.Path(root)
        files = sorted([q.resolve().as_posix() for q in rootp.rglob("*.mp4")])
        for p in files: f.write(esc(p))
print("Liste concat générée :", "/tmp/concat_ffmpeg.txt")
PY

# Concat sans ré-encodage (copie binaire)
ffmpeg -nostdin -hide_banner -y -f concat -safe 0 -i "$LIST" -c copy compil_finale.mp4 < /dev/null
echo "✅ OK -> compil_finale.mp4"
