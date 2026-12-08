#!/bin/bash
# Test veloci su visore: taglia un tratto da un mp4 e ne fa varianti diverse.
# Uso: tools/test_visore.sh <sorgente.mp4> <inizio_s> [durata_s=15] [cartella_out]
# Se adb vede un visore, copia i file in /sdcard/Movies/test_visore/.
set -euo pipefail

SRC="${1:?sorgente}"; SS="${2:?inizio in secondi}"; T="${3:-15}"
OUT="${4:-./test_visore}"
mkdir -p "$OUT"
BASE="$(basename "${SRC%.*}")_${SS}s"

echo "== t1: solo taglio (stesso flusso dell'originale)"
ffmpeg -hide_banner -loglevel error -y -ss "$SS" -t "$T" -i "$SRC" -c copy -tag:v hvc1 \
  -movflags +faststart "$OUT/${BASE}_t1_copy.mp4"

echo "== t2: HEVC hardware, bitrate costante 80M (veloce)"
ffmpeg -hide_banner -loglevel error -y -ss "$SS" -t "$T" -i "$SRC" -c:v hevc_videotoolbox \
  -b:v 80M -maxrate 80M -bufsize 160M -g 50 -tag:v hvc1 -c:a copy \
  -movflags +faststart "$OUT/${BASE}_t2_vt_cbr80.mp4"

echo "== t3: x265 senza B-frame, tetto sui picchi (piu' lento)"
ffmpeg -hide_banner -loglevel error -y -ss "$SS" -t "$T" -i "$SRC" -c:v libx265 -preset fast -crf 18 \
  -x265-params "bframes=0:keyint=50:min-keyint=50:vbv-maxrate=80000:vbv-bufsize=160000" \
  -tag:v hvc1 -c:a copy -movflags +faststart "$OUT/${BASE}_t3_x265_nob.mp4"

echo "== verifica (B-frame presenti? picchi di bitrate in Mb/s al secondo)"
for f in "$OUT/${BASE}"_t*.mp4; do
  bf=$(ffprobe -v error -select_streams v:0 -show_entries stream=has_b_frames -of csv=p=0 "$f")
  pk=$(ffprobe -v error -select_streams v:0 -show_entries packet=pts_time,size -of csv=p=0 "$f" |
       awk -F, '{s=int($1); b[s]+=$2} END{for(i in b){v=b[i]*8/1e6; if(v>m)m=v}; printf "%.0f", m}')
  echo "$(basename "$f"): has_b_frames=$bf  picco=${pk} Mb/s"
done

if command -v adb >/dev/null && adb get-state >/dev/null 2>&1; then
  echo "== copia sul visore"
  adb shell mkdir -p /sdcard/Movies/test_visore
  for f in "$OUT/${BASE}"_t*.mp4; do adb push "$f" /sdcard/Movies/test_visore/; done
else
  echo "(nessun visore via adb: copia a mano i file da $OUT)"
fi
