#' @keywords internal
#' @noRd
ass_header <- function() {
  c(
    "[Script Info]",
    "ScriptType: v4.00+",
    "",
    "[V4+ Styles]",
    paste(
      "Style: Default,Inter,42,&H00FFFFFF,&H000000FF,&H00000000,&H64000000,",
      "0,0,0,0,100,100,0,0,1,2,0,2,20,20,20,1",
      sep = ""
    ),
    "",
    "[Events]",
    "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"
  )
}

