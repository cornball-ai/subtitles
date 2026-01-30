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
Invisibly returns the `file` path for piping.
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
\dontrun{
  library(audio.whisper)
  model <- whisper("base")
  result <- predict(model, "audio.wav", language = "en")
  whisper_to_srt(result, "captions.srt")
}

}
\seealso{
[whisper_to_ass()] for ASS format with styling support.
}
