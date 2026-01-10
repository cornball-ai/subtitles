# subtitles

Subtitle generation and FFmpeg rendering. Part of [cornyverse](~/cornyverse).

## Exports

| Function | Purpose |
|----------|---------|
| `whisper_to_srt(x, file)` | Convert Whisper output to SRT |
| `whisper_to_ass(x, file)` | Convert to ASS with styling |
| `burn_subtitles(video, subtitles, output)` | Render subtitles into video |

## ASS Presets

- **shorts**: 9:16, large font, bottom margin for mobile UI
- **horizontal**: 16:9, smaller font

## Key Constraints

- Always emit `PlayResX`/`PlayResY` (required for libass)
- Minimum karaoke duration of 1 (prevents `\k0` silent failures)
- Explicit dialogue margins (don't rely on style defaults)
- Line breaks with `\N` (never rely on auto-wrap)

## System Requirements

- FFmpeg >= 5.0
- libass
