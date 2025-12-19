#' Convert Whisper Transcription to Advanced SubStation Alpha Format
#'
#' Converts transcription to ASS format with optional word-level karaoke timing.
#'
#' @param x An object of class `"whisper_transcription"`.
#' @param file Path where the ASS file will be written.
#' @param karaoke Logical. If `TRUE` (default), include word-level timing using
#'   the `tokens` field. If `FALSE`, use segment-level timing only.
#' @param playres Numeric vector of length 2 specifying PlayResX and PlayResY
#'   (video resolution). Defaults to `c(1080, 1080)` for square videos (e.g., Shorts).
#' @param max_chars_per_line Maximum characters per line before wrapping. Default is 22
#'   (suitable for Shorts). Set to `NULL` to disable line breaking.
#' @param preset Style preset for subtitle rendering. Options: `"shorts"` (default, optimized
#'   for vertical/square videos with large fonts and thick outlines), `"horizontal"` (optimized
#'   for 16:9 videos with smaller fonts). Set to `NULL` to use minimal defaults.
#'
#' @return Invisibly returns the `file` path for piping.
#'
#' @details
#' When `karaoke = TRUE`, the function uses the `tokens` field for word-level
#' timing. This creates synchronized highlighting effects. If `karaoke = FALSE`,
#' only segment-level timing from the `data` field is used.
#'
#' **Karaoke guardrails**: When karaoke mode is enabled, the function:
#' - Validates that the `tokens` field exists and has required columns
#' - Filters out punctuation-only tokens for cleaner rendering
#' - Enforces minimum token duration (1 centisecond) to prevent rendering failures
#' - Normalizes spacing between tokens
#' - Provides clear error messages if karaoke requirements aren't met
#'
#' The ASS format includes styling information in the header (font size, colors,
#' positioning, etc.).
#'
#' The `playres` parameter sets the video resolution for subtitle rendering.
#' Common values: `c(1920, 1080)` for 16:9, `c(1080, 1920)` for 9:16 (vertical),
#' `c(1080, 1080)` for 1:1 (square).
#'
#' The `preset` parameter provides optimized styling configurations:
#' - `"shorts"`: Large fonts (56pt), thick outline (3px), shadow, optimized for vertical/square videos
#' - `"horizontal"`: Medium fonts (42pt), thinner outline (2px), optimized for 16:9 landscape videos
#'
#' @examples
#' \dontrun{
#'   # With karaoke (word-level timing)
#'   whisper_to_ass(result, "karaoke.ass", karaoke = TRUE)
#'
#'   # Without karaoke (segment-level only)
#'   whisper_to_ass(result, "simple.ass", karaoke = FALSE)
#'
#'   # For 16:9 video with horizontal preset
#'   whisper_to_ass(result, "wide.ass",
#'                  playres = c(1920, 1080),
#'                  preset = "horizontal")
#' }
#'
#' @seealso [whisper_to_srt()] for simpler SRT format.
#'
#' @export
whisper_to_ass <- function(x, file, karaoke = TRUE, playres = c(1080, 1080),
                           max_chars_per_line = 22, preset = "shorts") {
  stopifnot(inherits(x, "whisper_transcription"))

  # Validate karaoke requirements
  if (karaoke) {
    if (is.null(x$tokens) || !is.data.frame(x$tokens)) {
      stop(
        "karaoke = TRUE requires the 'tokens' field in the transcription object.\n",
        "Either set karaoke = FALSE or ensure your transcription includes token-level timing.",
        call. = FALSE
      )
    }
    required_cols <- c("segment", "token", "token_from", "token_to")
    missing_cols <- setdiff(required_cols, names(x$tokens))
    if (length(missing_cols) > 0) {
      stop(
        "karaoke = TRUE requires tokens field to have columns: ",
        paste(missing_cols, collapse = ", "),
        call. = FALSE
      )
    }
  }

  events <- character()

  if (karaoke) {
    tokens <- x$tokens

    # Filter out punctuation-only tokens for cleaner karaoke
    tokens$token_clean <- trimws(gsub("[[:punct:]]+", "", tokens$token))
    tokens <- tokens[nchar(tokens$token_clean) > 0, ]

    if (nrow(tokens) == 0) {
      stop(
        "No valid tokens found after filtering punctuation.\n",
        "Set karaoke = FALSE to use segment-level timing instead.",
        call. = FALSE
      )
    }

    for (seg in unique(tokens$segment)) {
      t <- tokens[tokens$segment == seg, ]

      start <- seconds_to_ass(time_to_seconds(t$token_from[1]))
      end   <- seconds_to_ass(time_to_seconds(t$token_to[nrow(t)]))

      text <- paste0("{", tokens_to_karaoke(t), "}")

      # Apply line breaking if requested (convert \n to \N for ASS format)
      # if (!is.null(max_chars_per_line)) {
      #   text <- insert_newline(text, width = max_chars_per_line)
      #   text <- gsub("\n", "\\\\N", text)
      # }

      events <- c(
        events,
        sprintf(
          "Dialogue: 0,%s,%s,Default,,40,40,80,,%s",
          start, end, text
        )
      )
    }

  } else {
    d <- x$data

    for (i in seq_len(nrow(d))) {
      start <- seconds_to_ass(time_to_seconds(d$from[i]))
      end   <- seconds_to_ass(time_to_seconds(d$to[i]))

      text <- trimws(d$text[i])

      # Apply line breaking if requested (convert \n to \N for ASS format)
      if (!is.null(max_chars_per_line)) {
        text <- insert_newline(text, width = max_chars_per_line)
        text <- gsub("\n", "\\\\N", text)
      }

      events <- c(
        events,
        sprintf(
          "Dialogue: 0,%s,%s,Default,,40,40,80,,%s",
          start, end, text
        )
      )
    }
  }

  writeLines(c(ass_header(playres, preset), events), file)
  invisible(file)
}
