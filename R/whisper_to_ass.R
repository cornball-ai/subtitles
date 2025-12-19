#' Convert Whisper Transcription to Advanced SubStation Alpha Format
#'
#' Converts transcription to ASS format with optional word-level karaoke timing.
#'
#' @param x An object of class `"whisper_transcription"`.
#' @param file Path where the ASS file will be written.
#' @param karaoke Logical. If `TRUE` (default), include word-level timing using
#'   the `tokens` field. If `FALSE`, use segment-level timing only.
#'
#' @return Invisibly returns the `file` path for piping.
#'
#' @details
#' When `karaoke = TRUE`, the function uses the `tokens` field for word-level
#' timing. This creates synchronized highlighting effects. If `karaoke = FALSE`,
#' only segment-level timing from the `data` field is used.
#'
#' The ASS format includes styling information in the header (font size, colors,
#' positioning, etc.).
#'
#' @examples
#' \dontrun{
#'   # With karaoke (word-level timing)
#'   whisper_to_ass(result, "karaoke.ass", karaoke = TRUE)
#'
#'   # Without karaoke (segment-level only)
#'   whisper_to_ass(result, "simple.ass", karaoke = FALSE)
#' }
#'
#' @seealso [whisper_to_srt()] for simpler SRT format.
#'
#' @export
whisper_to_ass <- function(x, file, karaoke = TRUE) {
  stopifnot(inherits(x, "whisper_transcription"))

  events <- character()

  if (karaoke) {
    tokens <- x$tokens

    for (seg in unique(tokens$segment)) {
      t <- tokens[tokens$segment == seg, ]

      start <- seconds_to_ass(time_to_seconds(t$token_from[1]))
      end   <- seconds_to_ass(time_to_seconds(t$token_to[nrow(t)]))

      text <- tokens_to_karaoke(t)

      events <- c(
        events,
        sprintf(
          "Dialogue: 0,%s,%s,Default,,0,0,0,,%s",
          start, end, text
        )
      )
    }

  } else {
    d <- x$data

    for (i in seq_len(nrow(d))) {
      start <- seconds_to_ass(time_to_seconds(d$from[i]))
      end   <- seconds_to_ass(time_to_seconds(d$to[i]))

      events <- c(
        events,
        sprintf(
          "Dialogue: 0,%s,%s,Default,,0,0,0,,%s",
          start, end, trimws(d$text[i])
        )
      )
    }
  }

  writeLines(c(ass_header(), events), file)
  invisible(file)
}
