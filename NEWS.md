# subtitles 0.1.1.4

- The speaker note added to the `karaoke = TRUE` error in 0.1.1.3 was
  appended to every tokenless transcription and claimed diarized output
  never carries word timings. Neither held: nothing detected diarization,
  and while OpenAI does not return words alongside speakers, other
  pipelines do. The note is now gated on the object actually carrying a
  `speaker` column, and says which services behave that way rather than
  generalising to all of them.

# subtitles 0.1.1.3

- The `karaoke = TRUE` error in `whisper_to_ass()` now names the case it
  cannot help with. Speaker-diarized transcriptions never carry word
  timings -- no request shape returns words alongside speakers -- so
  "ensure your transcription includes word-level timing" was advice that
  path could not act on. The message now says `karaoke = FALSE` is the only
  option there.

# subtitles 0.1.1.2

- `validate_ass()` no longer warns about zero margins on Dialogue lines that
  carry a `\pos` override. That tag places the event at absolute coordinates
  and libass ignores the margins, so zero is correct there. The check fired
  on every line of this package's own karaoke output, since
  `whisper_to_ass(karaoke = TRUE)` positions each word with `\pos` -- so a
  correctly written file was reported as suspect. The exemption is per line:
  an unpositioned line with zero margins is still flagged.

# subtitles 0.1.1.1

- `burn_subtitles()` now shells out to FFmpeg with base `system2()` instead of
  `processx`, dropping `processx` from Imports (base R does the same job).

# subtitles 0.1.1

Initial CRAN release.

## Features

- `whisper_to_srt()`: Convert Whisper-style transcriptions to SubRip (.srt)
- `whisper_to_ass()`: Convert to Advanced SubStation Alpha (.ass), with
  word-by-word caption events (`karaoke = TRUE`), per-word font sizing, and
  pixel-width line breaking; segments chunked by `max_lines`
- `words_to_tokens()`: Build token-level timing from a word-level data frame;
  applied automatically by `whisper_to_ass()` when `tokens` is missing
- `burn_subtitles()`: Render subtitles into video via FFmpeg, with
  `force_style` overrides and a `dry_run` mode
- `validate_ass()`: Lint ASS files for common libass rendering hazards
  (missing PlayRes, zero-length `\k` tags, margin issues)

## Styling

- Style presets: `"shorts"` (large bottom-anchored captions for vertical
  video), `"square"` (Instagram-style opaque grey box), `"horizontal"` (16:9)
- `playres` parameter for 16:9, 9:16, and 1:1 canvases; `PlayResX`/`PlayResY`
  always emitted
- Explicit dialogue margins and `\N` line breaks (no reliance on libass
  auto-wrap)

## Call-record sidecars

- Every file the package writes gets a JSON record at `<output>.json`: the
  resolved request plus a `media` block describing the delivered file (event
  count and time span for subtitles; fps, dimensions, and duration for
  video). Disable with `options(subtitles.sidecar = FALSE)`.
