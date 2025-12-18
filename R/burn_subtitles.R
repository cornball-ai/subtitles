burn_subtitles <- function(video, subtitles, output,
                           style = NULL,
                           overwrite = TRUE) {
  
  vf <- if (is.null(style)) {
    sprintf("subtitles=%s", subtitles)
  } else {
    sprintf(
      "subtitles=%s:force_style='%s'",
      subtitles, style
    )
  }
  
  args <- c(
    if (overwrite) "-y",
    "-i", video,
    "-vf", vf,
    "-c:a", "copy",
    output
  )
  
  processx::run("ffmpeg", args)
  invisible(output)
}


