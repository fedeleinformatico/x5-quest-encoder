# X5 → Quest Encoder

🇮🇹 [Leggi in italiano](README.it.md)

A desktop GUI (macOS and Windows) that turns a stitched **360° equirectangular
ProRes master** into an **MP4 ready for Meta Quest 3 / 3S**, with spherical
metadata already injected.

Built for footage from Insta360 **X5**, **X6** and **Pro 2**, stitched and
exported from Premiere. One Python file, no pip dependencies: it drives
FFmpeg and ExifTool and shows you every command it runs.

![X5 → Quest Encoder window](docs/img/gui.png)

> The app UI and the in-depth workflow guide are in Italian. This README
> covers everything you need to install and use it.

## Why

Getting 8K 360° video to look right in a Quest headset means juggling encoder
limits, bitrate caps, keyframe intervals, colour space flags and spherical
metadata — and a wrong setting only shows up once you put the headset on.
This tool bakes in settings that were measured (VMAF on real 8K ProRes
masters) and then checked in a Quest 3, so you get a good file on the first
try.

## Install

**macOS**

```bash
brew install ffmpeg exiftool
python3 x5_quest_encoder.py
```

You need Python 3 with Tkinter (included in the python.org installer; with
Homebrew Python run `brew install python-tk`). Or double-click
`Avvia X5 Encoder.command`.

**Windows**

Install FFmpeg with winget (`winget install Gyan.FFmpeg`), ExifTool with the
Windows installer from exiftool.org, and Python 3 from python.org. Then
double-click `Avvia X5 Encoder.bat`, which adds the winget and ExifTool
folders to the PATH.

## Features

- **Batch** encode ProRes/MOV files to `<name>_quest.mp4`, optionally to
  another drive.
- **Encoders**
  - **AV1** (libsvtav1, default): HEVC-at-200-Mbps quality at about 127 Mbps,
    hardware-decoded by the Quest 3.
  - **Hardware HEVC**: VideoToolbox on Mac, NVENC on Windows with an NVIDIA
    GPU. The fastest; use it if your player can't handle AV1.
  - **Hardware AV1**: NVENC, Windows/Linux only.
  - **Software HEVC** (libx265) with parameters tuned per resolution tier.
  - **H.264** for compatibility.
- **Scaling** with lanczos to native presets (8K, 6K 6016×3008, 5.7K).
  Downscale only: upscaling is blocked. Mono, stereo top-bottom (e.g. Pro 2
  3D, 1:1) and side-by-side.
- **Colour detection** from the source: SDR BT.709, HDR10 PQ, HLG.
- **360 metadata** (mono, top-bottom, side-by-side) via ExifTool with
  `LargeFileSupport` for files over 4 GB, plus "metadata only" and "verify"
  modes for existing MP4s.
- **Source analysis and advice**: when you add a file the GUI reads format,
  fps and colour, estimates encoding time (and the alternatives), and flags
  inconsistent settings — HDR/SDR, mono/stereo, CRF for 8K50/60, metadata
  off, disk too full — with an "apply suggestions" button. During a batch it
  shows the remaining time, and it learns your machine's real speed from
  each finished encode (`~/.x5_quest_encoder_speeds.json`).
- **Disk space check** before each file, and cleanup of truncated outputs.
- **Show command**: every ffmpeg/exiftool command is visible and
  copy-pasteable, so you can use them without the GUI.

## Recommended workflow (short version)

1. Stitch with Insta360's tools (Studio / plugin, Stitcher for the Pro 2).
   Never feed raw footage to FFmpeg.
2. Export **ProRes 422** from Premiere at native resolution.
3. Keep **native resolution and frame rate**, never upscale. Don't drop to
   30 fps: in the headset, with motion, it looks bad.
4. Check the source colour space.
5. AV1 at CRF 29 (8K50) or 28 (8K60), or HEVC with `-tag:v hvc1`; metadata
   with `exiftool -api LargeFileSupport=1`.
6. Test in the headset (DeoVR / Pigasus) while moving your head.

The full reference — why each choice, bits per pixel, 6K60 vs 8K30, Quest
limits, colour space, X6 Dolby Vision, manual commands — is in
[docs/Workflow_360_Quest3.md](docs/Workflow_360_Quest3.md) (Italian).

## Tested with

Mac M4 with FFmpeg 8.1, x265 4.2, SVT-AV1 4.1 and ExifTool 12.85, with VMAF
comparisons on real 8K ProRes masters; camera specs from Insta360's pages.
Choices were then verified on a Meta Quest 3 with 60 s clips: that is how AV1
became the default, 30 fps was ruled out and the useful bitrate settled at
about 130 Mbps. The Windows build was tested with NVENC on an NVIDIA RTX GPU.

## Tools

- `tools/bench_quality.sh`: encoder/CRF quality benchmark (VMAF).
- `tools/test_visore.sh`: cuts a short segment into several variants and, if
  `adb` sees a headset, copies them to it for side-by-side testing.

## Limitations

- Hardware encoding needs VideoToolbox (macOS) or an NVIDIA GPU (Windows).
  Without them, the software encoders still work.
- No HDR → SDR tone mapping: do it in Premiere.
- No ambisonic audio metadata (SA3D): use
  [google/spatial-media](https://github.com/google/spatial-media).
- Quest decoding thresholds come from third-party tests: Meta doesn't publish
  official decoder specs.

## Contributing

Issues and pull requests are welcome, in English or Italian — especially test
results with other cameras, players or headsets.

## License

[MIT](LICENSE).
