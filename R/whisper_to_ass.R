#' Convert Whisper Transcription to Advanced SubStation Alpha Format
#'
#' Converts transcription to ASS format with optional word-level karaoke timing.
#'
#' @param x An object of class `"whisper_transcription"`.
#' @param file Path where the ASS file will be written.
#' @param karaoke Logical. If `TRUE` (default), include word-level timing using
#'   the `tokens` field. If `FALSE`, use segment-level timing only.
#' @param playres Numeric vector of length 2 specifying PlayResX and PlayResY
#'   (video resolution). Defaults to `c(1080, 1080)` for square (1:1) video.
#' @param max_chars_per_line Maximum characters per line before wrapping when
#'   `karaoke = FALSE`. Default is 22. Set to `NULL` to disable line breaking.
#'   Karaoke mode computes its own pixel-width line breaks instead.
#' @param preset Style preset for subtitle rendering: `"shorts"` (default,
#'   large fonts with thick outlines for vertical video), `"square"`
#'   (Instagram-style opaque grey box), or `"horizontal"` (smaller fonts for
#'   16:9 landscape).
#' @param max_lines Maximum number of subtitle lines on screen at once (default 2).
#'   Segments that would produce more lines are split into multiple timed events.
#'   Set to `NULL` to disable splitting.
#'
#' @return Invisibly returns the `file` path for piping. A JSON call record
#'   is also written at `<file>.json` alongside the output, holding the
#'   resolved arguments and facts about the produced file (event count, time
#'   span). Disable the sidecar with `options(subtitles.sidecar = FALSE)`.
#'
#' @details
#' When `karaoke = TRUE`, the function uses the `tokens` field (built
#' automatically from a `words` field when `tokens` is missing) to emit
#' word-by-word caption events: each word is appended to the on-screen text
#' as it is spoken, with per-word font sizing (shorter words render larger).
#' Line breaks are pre-computed from pixel widths so earlier words stay in
#' place as new words appear. If `karaoke = FALSE`, only segment-level timing
#' from the `data` field is used.
#'
#' **Karaoke guardrails**: When karaoke mode is enabled, the function:
#' - Validates that the `tokens` field exists and has required columns
#' - Filters out punctuation-only tokens for cleaner rendering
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
#' - `"square"`: Instagram-style opaque grey box (Roboto 48pt bold, BorderStyle 3)
#' - `"horizontal"`: Medium fonts (42pt), thinner outline (2px), optimized for 16:9 landscape videos
#'
#' @examples
#' # Toy transcription object; real ones come from speech-to-text tooling
#' x <- structure(
#'   list(
#'     data = data.frame(
#'       from = c("00:00:01.000", "00:00:05.000"),
#'       to = c("00:00:05.000", "00:00:10.000"),
#'       text = c("Hello world", "This is a test")),
#'     tokens = data.frame(
#'       segment = c(1, 1, 2, 2, 2, 2),
#'       token = c("Hello", "world", "This", "is", "a", "test"),
#'       token_from = c("00:00:01.000", "00:00:02.000", "00:00:05.000",
#'                      "00:00:06.000", "00:00:07.000", "00:00:08.000"),
#'       token_to = c("00:00:02.000", "00:00:05.000", "00:00:06.000",
#'                    "00:00:07.000", "00:00:08.000", "00:00:10.000"))),
#'   class = "whisper_transcription")
#'
#' # With karaoke (word-by-word captions)
#' f <- tempfile(fileext = ".ass")
#' whisper_to_ass(x, f, karaoke = TRUE)
#'
#' # Segment-level only, 16:9 canvas with horizontal preset
#' f2 <- tempfile(fileext = ".ass")
#' whisper_to_ass(x, f2, karaoke = FALSE,
#'                playres = c(1920, 1080), preset = "horizontal")
#'
#' unlink(c(f, f2, paste0(c(f, f2), ".json")))
#'
#' @seealso [whisper_to_srt()] for simpler SRT format.
#'
#' @export
whisper_to_ass <- function(x, file, karaoke = TRUE, playres = c(1080, 1080),
                           max_chars_per_line = 22, preset = "shorts",
                           max_lines = 2) {
    .sidecar_arm(environment(), "file")
    stopifnot(inherits(x, "whisper_transcription"))

    # Build tokens from words if needed
    if (karaoke && (is.null(x$tokens) || !is.data.frame(x$tokens))) {
        if (!is.null(x$words) && is.data.frame(x$words) && nrow(x$words) > 0) {
            # words_to_tokens needs segments with start/end columns
            segs <- if (!is.null(x$segments)) {
                x$segments
            } else if (!is.null(x$data)) {
                # whisper_transcription uses from/to; rename for words_to_tokens
                s <- x$data
                if ("from" %in% names(s)) {
                    s$start <- time_to_seconds(s$from)
                }
                if ("to" %in% names(s)) {
                    s$end <- time_to_seconds(s$to)
                }
                s
            }
            if (!is.null(segs) && nrow(segs) > 0) {
                x$tokens <- words_to_tokens(x$words, segs)
            }
        }
    }

    # Validate karaoke requirements
    if (karaoke) {
        if (is.null(x$tokens) || !is.data.frame(x$tokens)) {
            # The extra line is for speaker-labelled input only. Some
            # diarizing pipelines return words and speakers together and
            # this is just a missing argument for them, so the note is
            # gated on the object actually carrying labels rather than
            # appended to every tokenless transcription.
            note <- if (has_speaker_labels(x)) {
                paste0("\nThis transcription carries speaker labels but no ",
                       "word timings. Some services -- OpenAI's diarizing ",
                       "models among them -- do not return the two ",
                       "together, in which case karaoke = FALSE is the only ",
                       "option. If yours does return word timings, pass ",
                       "them as a 'words' or 'tokens' field.")
            } else {
                ""
            }
            stop(
                 "karaoke = TRUE requires 'tokens' or 'words' field in the transcription object.\n",
                 "Either set karaoke = FALSE or ensure your transcription includes word-level timing.",
                 note,
                 call. = FALSE
            )
        }
        required_cols <- c("segment", "token", "token_from", "token_to")
        missing_cols <- setdiff(required_cols, names(x$tokens))
        if (length(missing_cols) > 0) {
            stop("karaoke = TRUE requires tokens field to have columns: ",
                 paste(missing_cols, collapse = ", "), call. = FALSE)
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
            if (nch <= 2) {
                round(base * 1.6)
            } else
            if (nch <= 4) {
                round(base * 1.3)
            } else
            if (nch <= 7) {
                base
            } else {
                round(base * 0.85)
            }

        }

        for (seg in unique(tokens$segment)) {
            seg_tokens <- tokens[tokens$segment == seg,]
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
                if (j > 1) {
                    space_width <- base_fs * 0.3
                } else {
                    space_width <- 0
                }
                if (j > 1 &&
                    (x_cursor + space_width + word_width) > avail_width) {
                    line_break_before[j] <- TRUE
                    x_cursor <- word_width
                } else {
                    x_cursor <- x_cursor + space_width + word_width
                }
            }

            # Compute line assignments
            n_lines <- 1 + sum(line_break_before)
            line_height <- round(max(sizes) * 1.4)
            anchor_x <- style$margin_l

            # Assign each word to a line number (1-based)
            word_line <- integer(length(words))
            current_line <- 1L
            for (j in seq_along(words)) {
                if (line_break_before[j]) {
                    current_line <- current_line + 1L
                }
                word_line[j] <- current_line
            }

            # If within max_lines (or max_lines is NULL), render as before
            if (is.null(max_lines) || n_lines <= max_lines) {
                anchor_y <- playres[2] - style$margin_v - n_lines * line_height

                for (j in seq_along(words)) {
                    start <- seconds_to_ass(time_to_seconds(seg_tokens$token_from[j]))
                    if (j < length(words)) {
                        end <- seconds_to_ass(time_to_seconds(seg_tokens$token_from[j + 1]))
                    } else {
                        end <- seg_end
                    }

                    parts <- character(j)
                    for (k in seq_len(j)) {
                        prefix <- if (line_break_before[k]) "\\N" else if (k > 1) " " else ""
                        parts[k] <- sprintf("%s{\\fs%d}%s", prefix, sizes[k], words[k])
                    }
                    text <- sprintf("{\\an7\\pos(%d,%d)}%s",
                                    anchor_x, anchor_y, paste0(parts, collapse = ""))

                    events <- c(events,
                                sprintf("Dialogue: 0,%s,%s,Default,,0,0,0,,%s", start, end, text))
                }
            } else {
                # Split into chunks of max_lines lines each
                n_chunks <- ceiling(n_lines / max_lines)
                for (ci in seq_len(n_chunks)) {
                    line_start <- (ci - 1L) * max_lines + 1L
                    line_end <- min(ci * max_lines, n_lines)
                    display_lines <- line_end - line_start + 1L

                    # Find word indices belonging to this chunk's lines
                    chunk_idx <- which(word_line >= line_start &
                                       word_line <= line_end)
                    if (length(chunk_idx) == 0) {
                        next
                    }

                    anchor_y <- playres[2] - style$margin_v - display_lines * line_height

                    # Chunk timing: first word start to last word end
                    chunk_start_s <- time_to_seconds(seg_tokens$token_from[chunk_idx[1]])
                    chunk_end_s <- time_to_seconds(seg_tokens$token_to[chunk_idx[length(chunk_idx)]])
                    chunk_end_ass <- seconds_to_ass(chunk_end_s)

                    # Build accumulating words within this chunk
                    for (jj in seq_along(chunk_idx)) {
                        wi <- chunk_idx[jj]
                        start <- seconds_to_ass(time_to_seconds(seg_tokens$token_from[wi]))

                        if (jj < length(chunk_idx)) {
                            end <- seconds_to_ass(time_to_seconds(seg_tokens$token_from[chunk_idx[jj + 1]]))
                        } else {
                            end <- chunk_end_ass
                        }

                        # Build text for all words shown so far in this chunk
                        parts <- character(jj)
                        for (kk in seq_len(jj)) {
                            wk <- chunk_idx[kk]
                            # Line break relative to chunk (first word of chunk never breaks)
                            is_break <- kk > 1 &&
                            word_line[wk] != word_line[chunk_idx[kk - 1]]
                            prefix <- if (is_break) "\\N" else if (kk > 1) " " else ""
                            parts[kk] <- sprintf("%s{\\fs%d}%s", prefix, sizes[wk], words[wk])
                        }
                        text <- sprintf("{\\an7\\pos(%d,%d)}%s",
                                        anchor_x, anchor_y, paste0(parts, collapse = ""))

                        events <- c(events,
                                    sprintf("Dialogue: 0,%s,%s,Default,,0,0,0,,%s", start, end, text))
                    }
                }
            }
        }

    } else {
        d <- x$data

        for (i in seq_len(nrow(d))) {
            seg_start_s <- time_to_seconds(d$from[i])
            seg_end_s <- time_to_seconds(d$to[i])

            text <- trimws(d$text[i])

            # Apply line breaking if requested
            if (!is.null(max_chars_per_line)) {
                text <- insert_newline(text, width = max_chars_per_line)
            }

            # Split into lines and chunk by max_lines
            text_lines <- strsplit(text, "\n")[[1]]

            if (!is.null(max_lines) && length(text_lines) > max_lines) {
                # Split into chunks of max_lines lines each
                n_chunks <- ceiling(length(text_lines) / max_lines)
                chunk_dur <- (seg_end_s - seg_start_s) / n_chunks

                for (ci in seq_len(n_chunks)) {
                    idx_start <- (ci - 1L) * max_lines + 1L
                    idx_end <- min(ci * max_lines, length(text_lines))
                    chunk_text <- paste(text_lines[idx_start:idx_end], collapse = "\\N")

                    cs <- seconds_to_ass(seg_start_s + (ci - 1) * chunk_dur)
                    ce <- seconds_to_ass(seg_start_s + ci * chunk_dur)

                    events <- c(
                                events,
                                sprintf("Dialogue: 0,%s,%s,Default,,40,40,80,,%s", cs, ce, chunk_text)
                    )
                }
            } else {
                # Fits within max_lines — single event
                ass_text <- gsub("\n", "\\\\N", text)
                start <- seconds_to_ass(seg_start_s)
                end <- seconds_to_ass(seg_end_s)

                events <- c(
                            events,
                            sprintf("Dialogue: 0,%s,%s,Default,,40,40,80,,%s", start, end, ass_text)
                )
            }
        }
    }

    writeLines(c(ass_header(playres, preset), events), file)
    invisible(file)
}
