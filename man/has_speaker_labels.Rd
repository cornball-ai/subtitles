% tinyrox says don't edit this manually, but it can't stop you!
\name{has_speaker_labels}
\alias{has_speaker_labels}
\title{Does a Transcription Carry Speaker Labels?}
\usage{
has_speaker_labels(x)
}
\arguments{
\item{x}{A transcription object.}
}
\value{
`TRUE` if a non-empty `speaker` column is present, else `FALSE`.
}
\description{
Detects the shape a diarizing transcriber leaves behind: a `speaker`
column alongside the timing, on either `segments` or `data`. Used to
decide whether an error message should mention diarization, so the
mention is scoped to input that actually has speakers rather than
appended to every transcription missing word timings.
}
\details{
Deliberately shape-based rather than provider-based. This package takes
structured output from several transcribers, and diarization is not a
single vendor's feature: some pipelines return words and speakers
together, others only speakers. What matters here is what the object in
hand contains.

}
\keyword{internal}
