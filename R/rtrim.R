#' @keywords internal
#' @noRd
rtrim <- function(s) {
    # Helper function to trim right spaces
    sub(" +$", "", s)
}
