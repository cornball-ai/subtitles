# subtitles 0.1.0

Initial CRAN release.

## Features

- `whisper_to_srt()`: Convert Whisper transcription to SubRip (.srt) format
- `whisper_to_ass()`: Convert to Advanced SubStation Alpha (.ass) format with optional word-level karaoke timing
- `burn_subtitles()`: Render subtitles into video files using FFmpeg

## Design principles

- CLI-first: FFmpeg is the authoritative subtitle rendering engine
- Transparent: FFmpeg arguments and errors surface directly
- Artifact-focused: Subtitle files (.srt, .ass) are first-class outputs
- Minimal scope: Does not perform speech recognition or video editing
