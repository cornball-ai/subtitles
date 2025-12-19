#' @keywords internal
#' @noRd
ass_header <- function(playres = c(1080, 1080), preset = "shorts") {
  style <- get_style_preset(preset)
  style_line <- format_ass_style(style)

  c(
    "[Script Info]",
    "ScriptType: v4.00+",
    sprintf("PlayResX: %d", playres[1]),
    sprintf("PlayResY: %d", playres[2]),
    "",
    "[V4+ Styles]",
    style_line,
    "",
    "[Events]",
    "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"
  )
}

