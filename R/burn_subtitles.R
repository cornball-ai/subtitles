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
#' @param dry_run Logical. If `TRUE`, return the FFmpeg command without executing it.
#'   Useful for debugging. Default is `FALSE`.
#'
#' @return Invisibly returns the `output` path. If `dry_run = TRUE`, returns the
#'   FFmpeg command as a character string. On a real run a JSON call record
#'   is also written at `<output>.json` alongside the video, holding the
#'   resolved arguments and facts about the produced file (fps, dimensions,
#'   duration). Disable the sidecar with `options(subtitles.sidecar = FALSE)`.
#'
#' @details
#' This function requires FFmpeg (>= 5.0) with libass support on your system PATH.
#' Verify installation: `system("ffmpeg -version")`.
#'
#' FFmpeg invocation is transparent: all arguments are passed directly to the
#' `ffmpeg` binary. Errors surface with FFmpeg's stderr visible for diagnostics.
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
#' @export
burn_subtitles <- function(video, subtitles, output, style = NULL,
                           overwrite = TRUE, dry_run = FALSE) {
    .sidecar_arm(environment())

    # Normalize paths
    video <- normalizePath(video, mustWork = TRUE)
    subtitles <- normalizePath(subtitles, mustWork = TRUE)
    output <- normalizePath(output, mustWork = FALSE)

    # Escape paths for FFmpeg (especially important for paths with spaces)
    subtitles_escaped <- gsub("\\\\", "/", subtitles)
    subtitles_escaped <- gsub(":", "\\\\:", subtitles_escaped)
    # A bare ' ends the filter's quoted string: close, escape the quote, reopen
    subtitles_escaped <- gsub("'", "'\\\\''", subtitles_escaped)

    vf <- if (is.null(style)) {
        sprintf("subtitles='%s'", subtitles_escaped)
    } else {
        sprintf("subtitles='%s':force_style='%s'", subtitles_escaped, style)
    }

    args <- c(if (overwrite) "-y", "-i", video, "-vf", vf, "-c:a",
              "copy", output)

    # If dry_run, return the command without executing
    if (dry_run) {
        cmd <- paste("ffmpeg", paste(args, collapse = " "))
        return(cmd)
    }

    # Run FFmpeg. system2() runs via the shell, so shQuote() each arg to keep the
    # filtergraph (subtitles='...':force_style='...') intact through sh -c / cmd.exe;
    # the filter-level escaping above is a separate layer and still required.
    # stderr is captured so it can be surfaced on failure.
    err <- suppressWarnings(system2("ffmpeg", shQuote(args),
                                    stdout = FALSE, stderr = TRUE))
    status <- attr(err, "status")

    # Surface stderr if FFmpeg failed
    if (!is.null(status) && !identical(as.integer(status), 0L)) {
        stop("FFmpeg failed with status ", status, ":\n",
             paste(err, collapse = "\n"), call. = FALSE)
    }

    invisible(output)
}
