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
- Missing or zero margins in Dialogue lines (may be covered by UI)
- Missing or invalid Style definition

Use this function to debug ASS files that aren't rendering as expected.
}
\examples{
\dontrun{
  # Create an ASS file
  whisper_to_ass(result, "test.ass")

  # Validate it before burning
  validate_ass("test.ass")

  # If validation passes, burn subtitles
  burn_subtitles("video.mp4", "test.ass", "output.mp4")
}

}
