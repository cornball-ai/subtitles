#' @keywords internal
#' @noRd
ass_header <- function(playres = c(1080, 1080), preset = "shorts") {
    if (!is.numeric(playres) || length(playres) != 2) {
        stop("playres must be a numeric vector of length 2", call. = FALSE)
    }

    style <- format_ass_style(get_style_preset(preset))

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
