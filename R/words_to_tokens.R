#' Convert word-level timestamps to tokens format
#'
#' Converts a data frame of word timestamps (as returned by whisper with
#' `word_timestamps = TRUE`) into the `tokens` format expected by
#' [whisper_to_ass()] for karaoke rendering.
#'
#' @param words Data frame with columns `word` (character), `start` (numeric
#'   seconds), `end` (numeric seconds).
#' @param segments Data frame with columns `start` (numeric seconds), `end`
#'   (numeric seconds), `text` (character). Used to assign words to segments.
#' @return Data frame with columns `segment`, `token`, `token_from`, `token_to`
#'   suitable for use as `x$tokens` in a whisper_transcription object.
#'
#' @examples
#' \dontrun{
#'   result <- whisper::transcribe(file, word_timestamps = TRUE)
#'   tokens <- words_to_tokens(result$words, result$segments)
#'   obj <- structure(
#'     list(data = ..., text = result$text, tokens = tokens),
#'     class = "whisper_transcription"
#'   )
#' }
#'
#' @export
words_to_tokens <- function(words, segments) {
    if (is.null(words) || nrow(words) == 0) {
        stop("words data frame is empty", call. = FALSE)
    }
    if (is.null(segments) || nrow(segments) == 0) {
        stop("segments data frame is empty", call. = FALSE)
    }

    # Assign each word to a segment based on its start time
    seg_starts <- segments$start
    word_seg <- integer(nrow(words))
    for (i in seq_len(nrow(words))) {
        word_seg[i] <- max(which(seg_starts <= words$start[i]))
    }

    # Convert seconds to HH:MM:SS.mmm format
    secs_to_ts <- function(secs) {
        hrs <- floor(secs / 3600)
        mins <- floor((secs %% 3600) / 60)
        s <- secs %% 60
        sprintf("%02d:%02d:%06.3f", hrs, mins, s)
    }

    data.frame(segment = word_seg, token = words$word,
               token_from = vapply(words$start, secs_to_ts, character(1)),
               token_to = vapply(words$end, secs_to_ts, character(1)),
               stringsAsFactors = FALSE)
}
