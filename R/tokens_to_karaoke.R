#' @keywords internal
#' @noRd
tokens_to_karaoke <- function(tokens) {
  secs_from <- vapply(tokens$token_from, time_to_seconds, numeric(1))
  secs_to   <- vapply(tokens$token_to,   time_to_seconds, numeric(1))

  durations <- seconds_to_cs(secs_to - secs_from)

  paste0(
    "{",
    paste0("\\k", durations, " ", tokens$token, collapse = ""),
    "}"
  )
}

