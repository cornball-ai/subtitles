whisper_to_srt <- function(x, file) {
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

