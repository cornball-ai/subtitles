#' Burn Subtitles into Video Using FFmpeg
#'
#' Invokes FFmpeg to render subtitles into a video file. Supports SRT and ASS formats.
#'
#' @param video Path to source video file.
#' @param subtitles Path to subtitle file (.srt or .ass).
#' @param output Path for output video file.
#' @param style Optional ASS style override string passed to FFmpeg's subtitles filter.
#'   Example: `"FontSize=36,Outline=2,Shadow=1"`.
#' @param overwrite Logical. If `TRUE` (default), overwrite output without prompting.
#'   If `FALSE`, refuse to overwrite existing files.
#'
#' @return Invisibly returns the `output` path.
#'
#' @details
#' This function requires FFmpeg (>= 5.0) with libass support on your system PATH.
#' Verify installation: `system("ffmpeg -version")`.
#'
#' FFmpeg invocation is transparent: all arguments are passed directly to the
#' `ffmpeg` binary. Errors surface via processx with stderr visible for diagnostics.
#'
#' The function uses FFmpeg's `subtitles` filter with audio passthrough (`-c:a copy`).
#'
#' @examples
#' \dontrun{
#'   # Basic usage
#'   burn_subtitles("input.mp4", "captions.srt", "output.mp4")
#'
#'   # With custom styling
#'   burn_subtitles(
#'     "input.mp4",
#'     "captions.srt",
#'     "output.mp4",
#'     style = "FontSize=36,Outline=2,Shadow=1"
#'   )
#' }
#'
#' @importFrom processx run
#'
#' @export
burn_subtitles <- function(video, subtitles, output,
                           style = NULL,
                           overwrite = TRUE) {

  vf <- if (is.null(style)) {
    sprintf("subtitles=%s", subtitles)
  } else {
    sprintf(
      "subtitles=%s:force_style='%s'",
      subtitles, style
    )
  }

  args <- c(
    if (overwrite) "-y",
    "-i", video,
    "-vf", vf,
    "-c:a", "copy",
    output
  )

  processx::run("ffmpeg", args)
  invisible(output)
}


