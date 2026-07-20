#' @keywords internal
#' @noRd
time_to_seconds <- function(x) {
    # x: "HH:MM:SS.mmm"
    parts <- strsplit(x, "[:.]")[[1]]
    as.numeric(parts[1]) * 3600 +
    as.numeric(parts[2]) * 60 +
    as.numeric(parts[3]) +
    as.numeric(parts[4]) / 1000
}
