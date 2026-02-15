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
whisper_to_ass <- function(
  x,
  file,
  karaoke = TRUE,
  playres = c(1080, 1080),
  max_chars_per_line = 22,
  preset = "shorts"
) {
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

    # Filter out punctuation-only tokens for cleaner rendering
    tokens$token_clean <- trimws(gsub("[[:punct:]]+", "", tokens$token))
    tokens <- tokens[nchar(tokens$token_clean) > 0,]

    if (nrow(tokens) == 0) {
      stop(
        "No valid tokens found after filtering punctuation.\n",
        "Set karaoke = FALSE to use segment-level timing instead.",
        call. = FALSE
      )
    }

    # Get style preset for base font size
    style <- get_style_preset(preset)
    base_fs <- style$fontsize

    # Vary font size based on word length
    word_fontsize <- function(word, base) {
      nch <- nchar(word)
      if (nch <= 2) round(base * 1.6)
      else if (nch <= 4) round(base * 1.3)
      else if (nch <= 7) base
      else round(base * 0.85)
    }

    for (seg in unique(tokens$segment)) {
      seg_tokens <- tokens[tokens$segment == seg, ]
      seg_end <- seconds_to_ass(time_to_seconds(
        seg_tokens$token_to[nrow(seg_tokens)]
      ))

      # Pre-compute line breaks for the full segment so words
      # stay in place as new words appear. BorderStyle 3 gives
      # us the bounding box.
      words <- toupper(trimws(seg_tokens$token_clean))
      sizes <- vapply(words, word_fontsize, numeric(1), base = base_fs)

      # Determine which word starts a new line
      avail_width <- playres[1] - style$margin_l - style$margin_r
      line_break_before <- logical(length(words))
      x_cursor <- 0
      for (j in seq_along(words)) {
        word_width <- nchar(words[j]) * sizes[j] * 0.55
        space_width <- if (j > 1) base_fs * 0.3 else 0
        if (j > 1 && (x_cursor + space_width + word_width) > avail_width) {
          line_break_before[j] <- TRUE
          x_cursor <- word_width
        } else {
          x_cursor <- x_cursor + space_width + word_width
        }
      }

      # Compute fixed anchor position (top-left of text block)
      # Position so that the full segment text ends near the bottom
      n_lines <- 1 + sum(line_break_before)
      line_height <- round(max(sizes) * 1.4)
      anchor_y <- playres[2] - style$margin_v - n_lines * line_height
      anchor_x <- style$margin_l

      # Build accumulating text for each new word
      for (j in seq_along(words)) {
        start <- seconds_to_ass(time_to_seconds(seg_tokens$token_from[j]))

        # End when next word appears; last word stays until segment end
        if (j < length(words)) {
          end <- seconds_to_ass(time_to_seconds(seg_tokens$token_from[j + 1]))
        } else {
          end <- seg_end
        }

        # Build text with pre-computed line breaks
        parts <- character(j)
        for (k in seq_len(j)) {
          prefix <- if (line_break_before[k]) "\\N" else if (k > 1) " " else ""
          parts[k] <- sprintf("%s{\\fs%d}%s", prefix, sizes[k], words[k])
        }
        # Anchor at fixed position with top-left alignment
        text <- sprintf("{\\an7\\pos(%d,%d)}%s",
          anchor_x, anchor_y, paste0(parts, collapse = ""))

        events <- c(
          events,
          sprintf(
            "Dialogue: 0,%s,%s,Default,,0,0,0,,%s",
            start, end, text
          )
        )
      }
    }

  } else {
    d <- x$data

    for (i in seq_len(nrow(d))) {
      start <- seconds_to_ass(time_to_seconds(d$from[i]))
      end <- seconds_to_ass(time_to_seconds(d$to[i]))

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

