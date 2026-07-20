% tinyrox says don't edit this manually, but it can't stop you!
\name{burn_subtitles}
\alias{burn_subtitles}
\title{Burn Subtitles into Video Using FFmpeg}
\usage{
burn_subtitles(video, subtitles, output, style = NULL, overwrite = TRUE,
               dry_run = FALSE)
}
\arguments{
\item{video}{Path to source video file.}

\item{subtitles}{Path to subtitle file (.srt or .ass).}

\item{output}{Path for output video file.}

\item{style}{Optional ASS style override string passed to FFmpeg's subtitles filter.
Example: `"FontSize=36,Outline=2,Shadow=1"`.}

\item{overwrite}{Logical. If `TRUE` (default), overwrite output without prompting.
If `FALSE`, refuse to overwrite existing files.}

\item{dry_run}{Logical. If `TRUE`, return the FFmpeg command without executing it.
Useful for debugging. Default is `FALSE`.}
}
\value{
Invisibly returns the `output` path. If `dry_run = TRUE`, returns the
  FFmpeg command as a character string. On a real run a JSON call record
  is also written at `<output>.json` alongside the video, holding the
  resolved arguments and facts about the produced file (fps, dimensions,
  duration). Disable the sidecar with `options(subtitles.sidecar = FALSE)`.
}
\description{
Invokes FFmpeg to render subtitles into a video file. Supports SRT and ASS formats.
}
\details{
This function requires FFmpeg (>= 5.0) with libass support on your system PATH.
Verify installation: `system("ffmpeg -version")`.

FFmpeg invocation is transparent: all arguments are passed directly to the
`ffmpeg` binary. Errors surface via processx with stderr visible for diagnostics.

The function uses FFmpeg's `subtitles` filter with audio passthrough (`-c:a copy`).
}
\examples{
\dontrun{
  # Basic usage
  burn_subtitles("input.mp4", "captions.srt", "output.mp4")

  # With custom styling
  burn_subtitles(
    "input.mp4",
    "captions.srt",
    "output.mp4",
    style = "FontSize=36,Outline=2,Shadow=1"
  )
}

}
