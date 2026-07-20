#' @keywords internal
#' @noRd
get_style_preset <- function(preset = "shorts") {
    presets <- list(
                    shorts = list(
                                  fontname = "Inter",
                                  fontsize = 56,
                                  primary_color = "&H00FFFFFF", # White
                                  secondary_color = "&H000000FF", # Blue (for karaoke)
                                  outline_color = "&H00000000", # Black
                                  back_color = "&H78000000", # Semi-transparent black
                                  bold = 0,
                                  italic = 0,
                                  underline = 0,
                                  strikeout = 0,
                                  scale_x = 100,
                                  scale_y = 100,
                                  spacing = 0,
                                  angle = 0,
                                  border_style = 1,
                                  outline = 3, # Thick outline for readability
                                  shadow = 1, # Shadow for depth
                                  alignment = 2, # Bottom-center
                                  margin_l = 40,
                                  margin_r = 40,
                                  margin_v = 80, # Bottom margin
                                  encoding = 1
        ),
                    square = list(
                                  fontname = "Roboto",
                                  fontsize = 48,
                                  primary_color = "&H00FFFFFF", # White text (active word)
                                  secondary_color = "&H00808080", # Grey (inactive words, before karaoke fill)
                                  outline_color = "&H00404040", # Box fill color with BorderStyle 3
                                  back_color = "&H00404040", # Solid dark grey (no transparency)
                                  bold = 1,
                                  italic = 0,
                                  underline = 0,
                                  strikeout = 0,
                                  scale_x = 100,
                                  scale_y = 100,
                                  spacing = 0,
                                  angle = 0,
                                  border_style = 3, # Opaque box behind text (Instagram style)
                                  outline = 12, # Box padding around text
                                  shadow = 0,
                                  alignment = 2, # Bottom-center
                                  margin_l = 30,
                                  margin_r = 30,
                                  margin_v = 60,
                                  encoding = 1
        ),
                    horizontal = list(
                                      fontname = "Inter",
                                      fontsize = 42,
                                      primary_color = "&H00FFFFFF",
                                      secondary_color = "&H000000FF",
                                      outline_color = "&H00000000",
                                      back_color = "&H64000000",
                                      bold = 0,
                                      italic = 0,
                                      underline = 0,
                                      strikeout = 0,
                                      scale_x = 100,
                                      scale_y = 100,
                                      spacing = 0,
                                      angle = 0,
                                      border_style = 1,
                                      outline = 2, # Thinner outline for 16:9
                                      shadow = 0, # No shadow
                                      alignment = 2, # Bottom-center
                                      margin_l = 20,
                                      margin_r = 20,
                                      margin_v = 20, # Smaller margins
                                      encoding = 1
        )
    )

    if (!is.character(preset) || length(preset) != 1 ||
        !preset %in% names(presets)) {
        stop("Unknown preset. Must be one of: ",
             paste(names(presets), collapse = ", "), call. = FALSE)
    }

    presets[[preset]]
}

#' @keywords internal
#' @noRd
format_ass_style <- function(style) {
    paste0("Style: Default,", style$fontname, ",", style$fontsize, ",",
           style$primary_color, ",", style$secondary_color, ",",
           style$outline_color, ",", style$back_color, ",", style$bold,
           ",", style$italic, ",", style$underline, ",", style$strikeout,
           ",", style$scale_x, ",", style$scale_y, ",", style$spacing,
           ",", style$angle, ",", style$border_style, ",", style$outline,
           ",", style$shadow, ",", style$alignment, ",", style$margin_l,
           ",", style$margin_r, ",", style$margin_v, ",", style$encoding)
}
