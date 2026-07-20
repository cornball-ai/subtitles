#' @keywords internal
#' @noRd
seconds_to_ass <- function(sec) {
    h <- floor(sec / 3600)
    m <- floor((sec %% 3600) / 60)
    s <- sec %% 60
    sprintf("%d:%02d:%05.2f", h, m, s)
}
