#' Validate ASS Subtitle File
#'
#' Checks an ASS subtitle file for common issues that can cause rendering failures.
#' Useful for debugging subtitle problems before burning them into video.
#'
#' @param file Path to ASS subtitle file to validate.
#'
#' @return Invisibly returns `TRUE` if validation passes, `FALSE` if warnings were issued.
#'   Stops execution only for fatal errors.
#'
#' @details
#' This function checks for common ASS file issues:
#'
#' **Fatal errors (will stop):**
#' - File does not exist or cannot be read
#'
#' **Warnings (will continue):**
#' - Missing PlayResX or PlayResY (causes off-screen rendering)
#' - No Dialogue lines found (nothing to render)
#' - Zero-length karaoke tags (backslash-k0) present (causes silent failures)
#' - Missing or zero margins in Dialogue lines (may be covered by UI).
#'   Lines carrying a `\\pos` override are exempt: that tag sets absolute
#'   coordinates and libass ignores margins for them.
#' - Missing or invalid Style definition
#'
#' Use this function to debug ASS files that aren't rendering as expected.
#' Per-check progress is reported via `message()` and can be silenced with
#' `suppressMessages()`.
#'
#' @examples
#' x <- structure(
#'   list(data = data.frame(
#'     from = "00:00:01.000", to = "00:00:03.000", text = "Hello world")),
#'   class = "whisper_transcription")
#' f <- tempfile(fileext = ".ass")
#' whisper_to_ass(x, f, karaoke = FALSE)
#'
#' validate_ass(f)
#' unlink(c(f, paste0(f, ".json")))
#'
#' @export
validate_ass <- function(file) {
    # Fatal: file must exist
    if (!file.exists(file)) {
        stop("File not found: ", file, call. = FALSE)
    }

    # Read file
    lines <- tryCatch(
                      readLines(file, warn = FALSE),
                      error = function(e) {
        stop("Cannot read file: ", file, "\n", e$message, call. = FALSE)
    }
    )

    has_warnings <- FALSE
    message("Validating ASS file: ", file, "\n")

    # Check 1: PlayResX and PlayResY
    playres_x <- any(grepl("^PlayResX:", lines, ignore.case = TRUE))
    playres_y <- any(grepl("^PlayResY:", lines, ignore.case = TRUE))

    if (!playres_x || !playres_y) {
        warning("Missing PlayResX or PlayResY in [Script Info] section.\n",
                "This can cause subtitles to render off-screen.",
                call. = FALSE, immediate. = TRUE)
        has_warnings <- TRUE
    } else {
        message("\u2713 PlayResX and PlayResY present")
    }

    # Check 2: At least one Dialogue line
    dialogue_lines <- grep("^Dialogue:", lines, value = TRUE)
    if (length(dialogue_lines) == 0) {
        warning("No Dialogue lines found in file.\n",
                "The subtitle file will render nothing.",
                call. = FALSE, immediate. = TRUE)
        has_warnings <- TRUE
    } else {
        message("\u2713 Found ", length(dialogue_lines), " Dialogue line(s)")
    }

    # Check 3: No \k0 (zero-length karaoke)
    k0_matches <- grep("\\\\k0(?![0-9])", lines, perl = TRUE, value = TRUE)
    if (length(k0_matches) > 0) {
        warning("Found ", length(k0_matches), " line(s) with \\k0 tags.\n",
                "Zero-length karaoke tags cause libass to render nothing.\n",
                "This is likely a bug in karaoke generation.",
                call. = FALSE, immediate. = TRUE)
        has_warnings <- TRUE
    } else if (any(grepl("\\\\k[0-9]", lines))) {
        message("\u2713 No zero-length karaoke tags (\\k0) found")
    }

    # Check 4: Margins in Dialogue lines
    #
    # Skips lines carrying \pos: that tag places the event at absolute
    # coordinates and libass ignores the margins entirely, so zero margins
    # there are correct rather than a hazard. Without this exemption the
    # check fires on every line of our own karaoke output, which positions
    # each word with \pos -- a validator that warns about correct files
    # trains people to ignore it.
    if (length(dialogue_lines) > 0) {
        # Parse margins from Dialogue lines
        # Format: Dialogue: Layer,Start,End,Style,Name,MarginL,MarginR,MarginV,Effect,Text
        zero_margins <- 0
        positioned <- 0
        for (dl in dialogue_lines) {
            if (grepl("\\\\pos\\s*\\(", dl)) {
                positioned <- positioned + 1
                next
            }
            parts <- strsplit(dl, ",")[[1]]
            if (length(parts) >= 9) {
                margins <- parts[6:8]
                if (all(trimws(margins) == "0")) {
                    zero_margins <- zero_margins + 1
                }
            }
        }

        if (zero_margins > 0) {
            warning(zero_margins, " Dialogue line(s) have all margins set to 0.\n",
                    "Text may be covered by video UI (especially on mobile/Shorts).",
                    call. = FALSE, immediate. = TRUE)
            has_warnings <- TRUE
        } else if (positioned == length(dialogue_lines)) {
            message("\u2713 All Dialogue lines are positioned with \\pos ",
                    "(margins do not apply)")
        } else {
            message("\u2713 Dialogue lines have non-zero margins")
        }
    }

    # Check 5: Style definition exists
    style_lines <- grep("^Style:", lines, value = TRUE)
    if (length(style_lines) == 0) {
        warning("No Style definitions found.\n",
                "Dialogue lines reference styles that don't exist.",
                call. = FALSE, immediate. = TRUE)
        has_warnings <- TRUE
    } else {
        message("\u2713 Found ", length(style_lines), " Style definition(s)")
    }

    # Summary
    if (has_warnings) {
        message("\nValidation completed WITH WARNINGS.\n",
                "The file may not render correctly. Review warnings above.")
        invisible(FALSE)
    } else {
        message("\nValidation PASSED. File looks good.")
        invisible(TRUE)
    }
}
