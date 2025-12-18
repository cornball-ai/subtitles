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
