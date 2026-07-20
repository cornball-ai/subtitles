% tinyrox says don't edit this manually, but it can't stop you!
\name{whisper_to_srt}
\alias{whisper_to_srt}
\title{Convert Whisper Transcription to SubRip SRT Format}
\usage{
whisper_to_srt(x, file)
}
\arguments{
\item{x}{An object of class `"whisper_transcription"` with a `data` field
containing `from`, `to`, and `text` columns.}

\item{file}{Path where the SRT file will be written.}
}
\value{
Invisibly returns the `file` path for piping. A JSON call record
  is also written at `<file>.json` alongside the output, holding the
  resolved arguments and facts about the produced file (event count, time
  span). Disable the sidecar with `options(subtitles.sidecar = FALSE)`.
}
\description{
Converts a structured transcription object (e.g., from audio.whisper)
into a SubRip (.srt) subtitle file with numbered segments and timecodes.
}
\details{
The input must inherit from class `"whisper_transcription"`.
The `data` field must contain:
- `from`: Start time as "HH:MM:SS.mmm"
- `to`: End time as "HH:MM:SS.mmm"
- `text`: Segment text
}
\examples{
# Toy transcription object; real ones come from speech-to-text tooling
# such as the audio.whisper package
x <- structure(
  list(data = data.frame(
    from = c("00:00:00.000", "00:00:02.500"),
    to = c("00:00:02.500", "00:00:05.000"),
    text = c("Hello world", "Goodbye"))),
  class = "whisper_transcription")

f <- tempfile(fileext = ".srt")
whisper_to_srt(x, f)
readLines(f)
unlink(c(f, paste0(f, ".json")))

}
\seealso{
[whisper_to_ass()] for ASS format with styling support.
}
