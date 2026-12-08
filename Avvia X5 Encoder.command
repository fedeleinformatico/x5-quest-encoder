#!/bin/bash
# Doppio clic per avviare X5 → Quest Encoder.
cd "$(dirname "$0")" || exit 1
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
for c in ffmpeg ffprobe python3; do
  command -v "$c" >/dev/null || { echo "Manca $c (brew install ffmpeg exiftool)"; read -n1 -p "Premi un tasto..."; exit 1; }
done
python3 x5_quest_encoder.py
