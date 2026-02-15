#' @keywords internal
#' @noRd
ass_header <- function(
  playres = c(1080, 1080),
  preset = "shorts"
) {

  if (!is.numeric(playres) || length(playres) != 2) {
    stop("playres must be a numeric vector of length 2", call. = FALSE)
  }

  style <- switch(
    preset,
    "shorts" = paste(
      "Style: Default,Inter,56,&H00FFFFFF,&H000000FF,&H00000000,&H78000000,",
      "0,0,0,0,100,100,0,0,1,3,1,2,40,40,80,1",
      sep = ""
    ),
    "square" = paste(
      "Style: Default,Roboto,48,&H00FFFFFF,&H00808080,&H00404040,&H00404040,",
      "1,0,0,0,100,100,0,0,3,12,0,2,30,30,60,1",
      sep = ""
    ),
    "horizontal" = paste(
      "Style: Default,Inter,42,&H00FFFFFF,&H000000FF,&H00000000,&H64000000,",
      "0,0,0,0,100,100,0,0,1,2,0,2,20,20,20,1",
      sep = ""
    ),
    stop("Unknown preset: ", preset, call. = FALSE)
  )

  c(
    "[Script Info]",
    "ScriptType: v4.00+",
    paste0("PlayResX: ", playres[1]),
    paste0("PlayResY: ", playres[2]),
    "",
    "[V4+ Styles]",
    style,
    "",
    "[Events]",
    "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"
  )
}

