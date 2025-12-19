#' @keywords internal
#' @noRd
tokens_to_karaoke <- function(tokens) {
  secs_from <- vapply(tokens$token_from, time_to_seconds, numeric(1))
  secs_to   <- vapply(tokens$token_to,   time_to_seconds, numeric(1))

  durations <- seconds_to_cs(secs_to - secs_from)

  # Enforce minimum duration to prevent \k0 (which causes libass to render nothing)
  durations[durations < 1] <- 1

  # Normalize token spacing (trim and ensure single spaces)
  token_text <- trimws(tokens$token)
  token_text <- gsub("\\s+", " ", token_text)

  # Build karaoke string with proper spacing
  karaoke_parts <- paste0("\\k", durations, token_text)

  paste0(
    "{",
    paste(karaoke_parts, collapse = " "),
    "}"
  )
}

