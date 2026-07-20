% tinyrox says don't edit this manually, but it can't stop you!
\name{words_to_tokens}
\alias{words_to_tokens}
\title{Convert word-level timestamps to tokens format}
\usage{
words_to_tokens(words, segments)
}
\arguments{
\item{words}{Data frame with columns `word` (character), `start` (numeric
seconds), `end` (numeric seconds).}

\item{segments}{Data frame with columns `start` (numeric seconds), `end`
(numeric seconds), `text` (character). Used to assign words to segments.}
}
\value{
Data frame with columns `segment`, `token`, `token_from`, `token_to`
  suitable for use as `x$tokens` in a whisper_transcription object.
}
\description{
Converts a data frame of word timestamps (as returned by whisper with
`word_timestamps = TRUE`) into the `tokens` format expected by
[whisper_to_ass()] for karaoke rendering.
}
\examples{
words <- data.frame(
  word = c("Hello", "world"),
  start = c(0.0, 0.6),
  end = c(0.5, 1.2))
segments <- data.frame(start = 0, end = 1.2, text = "Hello world")
words_to_tokens(words, segments)

}
