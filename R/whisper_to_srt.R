#' Convert Whisper Transcription to SubRip SRT Format
#'
#' Converts a structured transcription object (e.g., from audio.whisper)
#' into a SubRip (.srt) subtitle file with numbered segments and timecodes.
#'
#' @param x An object of class `"whisper_transcription"` with a `data` field
#'   containing `from`, `to`, and `text` columns.
#' @param file Path where the SRT file will be written.
#'
#' @return Invisibly returns the `file` path for piping. A JSON call record
#'   is also written at `<file>.json` alongside the output, holding the
#'   resolved arguments and facts about the produced file (event count, time
#'   span). Disable the sidecar with `options(subtitles.sidecar = FALSE)`.
#'
#' @details
#' The input must inherit from class `"whisper_transcription"`.
#' The `data` field must contain:
#' - `from`: Start time as "HH:MM:SS.mmm"
#' - `to`: End time as "HH:MM:SS.mmm"
#' - `text`: Segment text
#'
#' @examples
#' \dontrun{
#'   # 'result' is a "whisper_transcription" object, e.g. from the
#'   # audio.whisper package (https://github.com/bnosac/audio.whisper):
#'   #   model <- audio.whisper::whisper("base")
#'   #   result <- predict(model, "audio.wav", language = "en")
#'   whisper_to_srt(result, "captions.srt")
#' }
#'
#' @seealso [whisper_to_ass()] for ASS format with styling support.
#'
#' @export
whisper_to_srt <- function(
  x,
  file
) {
  .sidecar_arm(environment(), "file")
  stopifnot(inherits(x, "whisper_transcription"))

  d <- x$data

  lines <- unlist(lapply(seq_len(nrow(d)), function(i) {
        c(
          i,
          paste0(d$from[i], " --> ", d$to[i]),
          trimws(d$text[i]),
          ""
        )
      }))

  writeLines(lines, file)
  invisible(file)
}

