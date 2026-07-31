# subtitles

Subtitle generation and FFmpeg rendering.

## Exports

| Function | Purpose |
|----------|---------|
| `whisper_to_srt(x, file)` | Convert Whisper output to SRT |
| `whisper_to_ass(x, file)` | Convert to ASS with styling |
| `burn_subtitles(video, subtitles, output)` | Render subtitles into video |
| `validate_ass(file)` | Lint ASS files for libass rendering hazards |
| `words_to_tokens(words, segments)` | Build token timing from word-level data |

## ASS Presets

- **shorts**: large font, thick outline, bottom margin for mobile UI
- **square**: 1:1, Instagram-style opaque grey box (BorderStyle 3)
- **horizontal**: 16:9, smaller font

Presets are the single source of style: `ass_header()` renders
`get_style_preset()` via `format_ass_style()`. Unknown presets error.

## Key Constraints

- Always emit `PlayResX`/`PlayResY` (required for libass)
- Karaoke mode emits accumulating word-by-word events with `{\fs}` sizing,
  not `\k` tags; `validate_ass()` still flags `\k0` in external files
- Explicit dialogue margins (don't rely on style defaults)
- Line breaks with `\N` (never rely on auto-wrap)

## Sidecars

Every written file gets a JSON call-record at `<output>.json` (request +
`media` block). Opt out: `options(subtitles.sidecar = FALSE)`. Shared
cornball_sidecar schema v1; see `R/sidecar.R`.

## System Requirements

- FFmpeg >= 5.0
- libass

## Before submitting to CRAN

Run this against the real working tree, every time:

```bash
bash tools/check_tarball.sh
```

`R CMD build` packages the working **directory**, not the git tree, and it
does not skip arbitrary dot-directories -- only a fixed known set. So any
untracked scratch left in the package root ships. This has already happened
twice: a `git worktree add` left a full second copy of whisper inside
whisper, and a temporary clone of an unrelated package in this repo's root
contributed 179 of 213 tarball entries (95% of the tarball).

CI runs the same validator, but **CI cannot catch this class** -- it checks
out a clean tree, so untracked local files do not exist there. The local run
is the only thing that sees them.
