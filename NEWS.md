# subtitles 0.1.0

Initial CRAN release.

## Features

- `whisper_to_srt()`: Convert Whisper transcription to SubRip (.srt) format
- `whisper_to_ass()`: Convert to Advanced SubStation Alpha (.ass) format with optional word-level karaoke timing
- `burn_subtitles()`: Render subtitles into video files using FFmpeg

## Critical Fixes

- **PlayResX/PlayResY always emitted**: ASS files now always include video resolution to prevent off-screen rendering
- **Zero-length karaoke protection**: Minimum duration of 1cs enforced to prevent silent libass failures
- **Explicit dialogue margins**: Margins now set in Dialogue lines (40,40,80) to prevent UI coverage in Shorts
- **Safe path handling**: FFmpeg paths now normalized and escaped, with proper error surfacing

## Enhancements

- **Style presets**: `preset` parameter with optimized configurations for different video formats:
  - `"shorts"` (default): Large fonts (56pt), thick outline (3px), shadow - optimized for vertical/square videos
  - `"horizontal"`: Medium fonts (42pt), thinner outline (2px) - optimized for 16:9 landscape
- **Karaoke guardrails**: When karaoke mode enabled:
  - Validates tokens field exists with required columns
  - Filters punctuation-only tokens automatically
  - Enforces minimum duration and normalizes spacing
  - Clear, actionable error messages when requirements not met
- **ASS validation**: New `validate_ass()` function for debugging subtitle files before rendering:
  - Checks for missing PlayResX/PlayResY
  - Detects zero-length karaoke tags (`\k0`)
  - Validates margins and style definitions
  - Warns about common rendering issues
- **Line breaking**: Automatic text wrapping with `max_chars_per_line` parameter (default 22 for Shorts)
- **PlayRes customization**: `playres` parameter for different video aspect ratios (16:9, 9:16, 1:1)
- **Dry run mode**: `dry_run` parameter in `burn_subtitles()` for debugging FFmpeg commands

## Design principles

- CLI-first: FFmpeg is the authoritative subtitle rendering engine
- Transparent: FFmpeg arguments and errors surface directly
- Artifact-focused: Subtitle files (.srt, .ass) are first-class outputs
- Minimal scope: Does not perform speech recognition or video editing
