#' Does a Transcription Carry Speaker Labels?
#'
#' Detects the shape a diarizing transcriber leaves behind: a `speaker`
#' column alongside the timing, on either `segments` or `data`. Used to
#' decide whether an error message should mention diarization, so the
#' mention is scoped to input that actually has speakers rather than
#' appended to every transcription missing word timings.
#'
#' Deliberately shape-based rather than provider-based. This package takes
#' structured output from several transcribers, and diarization is not a
#' single vendor's feature: some pipelines return words and speakers
#' together, others only speakers. What matters here is what the object in
#' hand contains.
#'
#' @param x A transcription object.
#' @return `TRUE` if a non-empty `speaker` column is present, else `FALSE`.
#' @keywords internal
has_speaker_labels <- function(x) {
    if (!is.list(x)) {
        return(FALSE)
    }
    for (part in list(x$segments, x$data)) {
        if (is.data.frame(part) && nrow(part) > 0 &&
            !is.null(part$speaker) &&
            any(!is.na(part$speaker) & nzchar(as.character(part$speaker)))) {
            return(TRUE)
        }
    }
    FALSE
}
