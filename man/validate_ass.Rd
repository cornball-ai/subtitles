% tinyrox says don't edit this manually, but it can't stop you!
\name{validate_ass}
\alias{validate_ass}
\title{Validate ASS Subtitle File}
\usage{
validate_ass(file)
}
\arguments{
\item{file}{Path to ASS subtitle file to validate.}
}
\value{
Invisibly returns `TRUE` if validation passes, `FALSE` if warnings were issued.
  Stops execution only for fatal errors.
}
\description{
Checks an ASS subtitle file for common issues that can cause rendering failures.
Useful for debugging subtitle problems before burning them into video.
}
\details{
This function checks for common ASS file issues:

**Fatal errors (will stop):**
- File does not exist or cannot be read

**Warnings (will continue):**
- Missing PlayResX or PlayResY (causes off-screen rendering)
- No Dialogue lines found (nothing to render)
- Zero-length karaoke tags (backslash-k0) present (causes silent failures)
- Missing or zero margins in Dialogue lines (may be covered by UI).
  Lines carrying a `\\pos` override are exempt: that tag sets absolute
  coordinates and libass ignores margins for them.
- Missing or invalid Style definition

Use this function to debug ASS files that aren't rendering as expected.
Per-check progress is reported via `message()` and can be silenced with
`suppressMessages()`.
}
\examples{
x <- structure(
  list(data = data.frame(
    from = "00:00:01.000", to = "00:00:03.000", text = "Hello world")),
  class = "whisper_transcription")
f <- tempfile(fileext = ".ass")
whisper_to_ass(x, f, karaoke = FALSE)

validate_ass(f)
unlink(c(f, paste0(f, ".json")))

}
