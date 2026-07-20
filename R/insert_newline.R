#' @keywords internal
#' @noRd
insert_newline <- function(s, width = 55) {
    # Insert newlines in long strings for caption display
    if (nchar(s) > width) {
        words <- strsplit(s, " ")[[1]]
        new_s <- ""
        line_length <- 0
        for (word in words) {
            new_s <- paste0(new_s, word, " ")
            line_length <- line_length + nchar(word) + 1
            if (line_length > width) {
                new_s <- paste0(rtrim(new_s), "\n")
                line_length <- 0
            }
        }
        return(rtrim(new_s))
    } else {
        return(s)
    }
}
