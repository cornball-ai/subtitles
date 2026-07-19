% tinyrox says don't edit this manually, but it can't stop you!
\name{whisper_to_ass}
\alias{whisper_to_ass}
\title{Convert Whisper Transcription to Advanced SubStation Alpha Format}
\usage{
whisper_to_ass(x, file, karaoke = TRUE, playres = c(1080, 1080),
               max_chars_per_line = 22, preset = "shorts", max_lines = 2)
}
\arguments{
\item{x}{An object of class `"whisper_transcription"`.}

\item{file}{Path where the ASS file will be written.}

\item{karaoke}{Logical. If `TRUE` (default), include word-level timing using
the `tokens` field. If `FALSE`, use segment-level timing only.}

\item{playres}{Numeric vector of length 2 specifying PlayResX and PlayResY
(video resolution). Defaults to `c(1080, 1080)` for square videos (e.g., Shorts).}

\item{max_chars_per_line}{Maximum characters per line before wrapping. Default is 22
(suitable for Shorts). Set to `NULL` to disable line breaking.}

\item{preset}{Style preset for subtitle rendering. Options: `"shorts"` (default, optimized
for vertical/square videos with large fonts and thick outlines), `"horizontal"` (optimized
for 16:9 videos with smaller fonts). Set to `NULL` to use minimal defaults.}

\item{max_lines}{Maximum number of subtitle lines on screen at once (default 2).
Segments that would produce more lines are split into multiple timed events.
Set to `NULL` to disable splitting.}
}
\value{
Invisibly returns the `file` path for piping. A JSON call record
  is also written at `<file>.json` alongside the output, holding the
  resolved arguments and facts about the produced file (event count, time
  span).
}
\description{
Converts transcription to ASS format with optional word-level karaoke timing.
}
\details{
When `karaoke = TRUE`, the function uses the `tokens` field for word-level
timing. This creates synchronized highlighting effects. If `karaoke = FALSE`,
only segment-level timing from the `data` field is used.

**Karaoke guardrails**: When karaoke mode is enabled, the function:
- Validates that the `tokens` field exists and has required columns
- Filters out punctuation-only tokens for cleaner rendering
- Enforces minimum token duration (1 centisecond) to prevent rendering failures
- Normalizes spacing between tokens
- Provides clear error messages if karaoke requirements aren't met

The ASS format includes styling information in the header (font size, colors,
positioning, etc.).

The `playres` parameter sets the video resolution for subtitle rendering.
Common values: `c(1920, 1080)` for 16:9, `c(1080, 1920)` for 9:16 (vertical),
`c(1080, 1080)` for 1:1 (square).

The `preset` parameter provides optimized styling configurations:
- `"shorts"`: Large fonts (56pt), thick outline (3px), shadow, optimized for vertical/square videos
- `"horizontal"`: Medium fonts (42pt), thinner outline (2px), optimized for 16:9 landscape videos
}
\examples{
\dontrun{
  # With karaoke (word-level timing)
  whisper_to_ass(result, "karaoke.ass", karaoke = TRUE)

  # Without karaoke (segment-level only)
  whisper_to_ass(result, "simple.ass", karaoke = FALSE)

  # For 16:9 video with horizontal preset
  whisper_to_ass(result, "wide.ass",
                 playres = c(1920, 1080),
                 preset = "horizontal")
}

}
\seealso{
[whisper_to_srt()] for simpler SRT format.
}
