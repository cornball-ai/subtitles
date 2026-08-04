% tinyrox says don't edit this manually, but it can't stop you!
\name{whisper_to_ass}
\alias{whisper_to_ass}
\title{Convert Whisper Transcription to Advanced SubStation Alpha Format}
\usage{
whisper_to_ass(
  x,
  file,
  karaoke = TRUE,
  playres = c(1080, 1080),
  max_chars_per_line = 22,
  preset = "shorts",
  max_lines = 2
)
}
\arguments{
\item{x}{An object of class `"whisper_transcription"`.}

\item{file}{Path where the ASS file will be written.}

\item{karaoke}{Logical. If `TRUE` (default), include word-level timing using
the `tokens` field. If `FALSE`, use segment-level timing only.}

\item{playres}{Numeric vector of length 2 specifying PlayResX and PlayResY
(video resolution). Defaults to `c(1080, 1080)` for square (1:1) video.}

\item{max_chars_per_line}{Maximum characters per line before wrapping when
`karaoke = FALSE`. Default is 22. Set to `NULL` to disable line breaking.
Karaoke mode computes its own pixel-width line breaks instead.}

\item{preset}{Style preset for subtitle rendering: `"shorts"` (default,
large fonts with thick outlines for vertical video), `"square"`
(Instagram-style opaque grey box), or `"horizontal"` (smaller fonts for
16:9 landscape).}

\item{max_lines}{Maximum number of subtitle lines on screen at once (default 2).
Segments that would produce more lines are split into multiple timed events.
Set to `NULL` to disable splitting.}
}
\value{
Invisibly returns the `file` path for piping. A JSON call record
  is also written at `<file>.json` alongside the output, holding the
  resolved arguments and facts about the produced file (event count, time
  span). Disable the sidecar with `options(subtitles.sidecar = FALSE)`.
}
\description{
Converts transcription to ASS format with optional word-level karaoke timing.
}
\details{
When `karaoke = TRUE`, the function uses the `tokens` field (built
automatically from a `words` field when `tokens` is missing) to emit
word-by-word caption events: each word is appended to the on-screen text
as it is spoken, with per-word font sizing (shorter words render larger).
Line breaks are pre-computed from pixel widths so earlier words stay in
place as new words appear. If `karaoke = FALSE`, only segment-level timing
from the `data` field is used.

**Karaoke guardrails**: When karaoke mode is enabled, the function:
- Validates that the `tokens` field exists and has required columns
- Filters out punctuation-only tokens for cleaner rendering
- Provides clear error messages if karaoke requirements aren't met

The ASS format includes styling information in the header (font size, colors,
positioning, etc.).

The `playres` parameter sets the video resolution for subtitle rendering.
Common values: `c(1920, 1080)` for 16:9, `c(1080, 1920)` for 9:16 (vertical),
`c(1080, 1080)` for 1:1 (square).

The `preset` parameter provides optimized styling configurations:
- `"shorts"`: Large fonts (56pt), thick outline (3px), shadow, optimized for vertical/square videos
- `"square"`: Instagram-style opaque grey box (Roboto 48pt bold, BorderStyle 3)
- `"horizontal"`: Medium fonts (42pt), thinner outline (2px), optimized for 16:9 landscape videos
}
\examples{
# Toy transcription object; real ones come from speech-to-text tooling
x <- structure(
  list(
    data = data.frame(
      from = c("00:00:01.000", "00:00:05.000"),
      to = c("00:00:05.000", "00:00:10.000"),
      text = c("Hello world", "This is a test")),
    tokens = data.frame(
      segment = c(1, 1, 2, 2, 2, 2),
      token = c("Hello", "world", "This", "is", "a", "test"),
      token_from = c("00:00:01.000", "00:00:02.000", "00:00:05.000",
                     "00:00:06.000", "00:00:07.000", "00:00:08.000"),
      token_to = c("00:00:02.000", "00:00:05.000", "00:00:06.000",
                   "00:00:07.000", "00:00:08.000", "00:00:10.000"))),
  class = "whisper_transcription")

# With karaoke (word-by-word captions)
f <- tempfile(fileext = ".ass")
whisper_to_ass(x, f, karaoke = TRUE)

# Segment-level only, 16:9 canvas with horizontal preset
f2 <- tempfile(fileext = ".ass")
whisper_to_ass(x, f2, karaoke = FALSE,
               playres = c(1920, 1080), preset = "horizontal")

unlink(c(f, f2, paste0(c(f, f2), ".json")))

}
\seealso{
[whisper_to_srt()] for simpler SRT format.
}
