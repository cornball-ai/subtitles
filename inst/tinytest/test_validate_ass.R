# Tests for validate_ass().
#
# The margin check is the interesting one: it must not fire on lines placed
# with \pos, where libass ignores margins outright. Before that exemption it
# warned on every line of this package's own karaoke output, so validate_ass()
# returned FALSE for a file whisper_to_ass() had just written correctly.

ass_file <- function(dialogue) {
    f <- tempfile(fileext = ".ass")
    writeLines(c(
        "[Script Info]",
        "ScriptType: v4.00+",
        "PlayResX: 1080",
        "PlayResY: 1080",
        "",
        "[V4+ Styles]",
        paste0("Format: Name, Fontname, Fontsize, PrimaryColour, ",
               "SecondaryColour, OutlineColour, BackColour, Bold, Italic, ",
               "Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, ",
               "BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, ",
               "MarginV, Encoding"),
        paste0("Style: Default,Roboto,48,&H00FFFFFF,&H00808080,&H00404040,",
               "&H00404040,1,0,0,0,100,100,0,0,3,12,0,2,30,30,60,1"),
        "",
        "[Events]",
        paste0("Format: Layer, Start, End, Style, Name, MarginL, MarginR, ",
               "MarginV, Effect, Text"),
        dialogue), f)
    f
}

quiet <- function(expr) suppressMessages(suppressWarnings(expr))

# NOTE: no on.exit() for the tempfiles. tinytest evaluates a test file
# expression by expression, so an on.exit() registered at top level runs the
# moment that expression finishes -- deleting the fixture before the next
# assertion reads it. Cleanup happens at the bottom instead.

# ---- zero margins WITHOUT \pos: still a warning ----

f <- ass_file("Dialogue: 0,0:00:00.00,0:00:02.00,Default,,0,0,0,,Hello")

expect_false(quiet(validate_ass(f)))
expect_warning(suppressMessages(validate_ass(f)), "margins set to 0")

# ---- zero margins WITH \pos: correct, so no warning ----
# \pos gives absolute coordinates; libass never consults the margins.

fp <- ass_file(paste0("Dialogue: 0,0:00:00.00,0:00:02.00,Default,,0,0,0,,",
                      "{\\an7\\pos(30,912)}Hello"))

expect_true(quiet(validate_ass(fp)))
expect_silent(suppressMessages(validate_ass(fp)))

# Whitespace between the tag and its parenthesis is legal in ASS.
fs <- ass_file(paste0("Dialogue: 0,0:00:00.00,0:00:02.00,Default,,0,0,0,,",
                      "{\\pos (30,912)}Hello"))

expect_true(quiet(validate_ass(fs)))

# ---- a positioned line does not excuse an unpositioned one ----
# The exemption is per line, not per file.

fm <- ass_file(c(
    paste0("Dialogue: 0,0:00:00.00,0:00:02.00,Default,,0,0,0,,",
           "{\\pos(30,912)}Positioned"),
    "Dialogue: 0,0:00:02.00,0:00:04.00,Default,,0,0,0,,Unpositioned"))

expect_false(quiet(validate_ass(fm)))
expect_warning(suppressMessages(validate_ass(fm)), "1 Dialogue line")

# ---- non-zero margins pass, positioned or not ----

fn <- ass_file("Dialogue: 0,0:00:00.00,0:00:02.00,Default,,30,30,60,,Hello")

expect_true(quiet(validate_ass(fn)))

# ---- the regression: our own karaoke output validates clean ----
# whisper_to_ass(karaoke = TRUE) positions every word with \pos, so every
# line had margins of 0 and the file was reported as suspect.

x <- structure(
    list(data = data.frame(
             from = c("00:00:00.000", "00:00:02.500"),
             to = c("00:00:02.500", "00:00:05.000"),
             text = c("thirty seconds", "contact light"),
             stringsAsFactors = FALSE),
         words = data.frame(
             word = c("thirty", "seconds", "contact", "light"),
             start = c(0.0, 1.2, 2.5, 3.8),
             end = c(1.2, 2.5, 3.8, 5.0),
             stringsAsFactors = FALSE)),
    class = "whisper_transcription")

for (karaoke in c(TRUE, FALSE)) {
    out <- tempfile(fileext = ".ass")
    quiet(whisper_to_ass(x, out, preset = "square", karaoke = karaoke))
    expect_true(quiet(validate_ass(out)),
                info = paste("karaoke:", karaoke))
    unlink(c(out, paste0(out, ".json")))
}

# ---- fatal case is unchanged ----

expect_error(validate_ass(tempfile(fileext = ".ass")), "File not found")

# ---- the karaoke refusal, and when it mentions speakers ----
# "add word-level timing" is unactionable when the transcriber returns
# speakers but not words, so the error says so. That note is gated on the
# object actually carrying labels: some diarizing pipelines return both, and
# for those this is just a missing argument.

tokenless <- function(speaker = NULL) {
    d <- data.frame(from = c("00:00:00.000", "00:00:02.000"),
                    to = c("00:00:02.000", "00:00:04.000"),
                    text = c("We copy you down, Eagle.",
                             "The Eagle has landed."),
                    stringsAsFactors = FALSE)
    segs <- data.frame(start = c(0, 2), end = c(2, 4), text = d$text,
                       stringsAsFactors = FALSE)
    if (!is.null(speaker)) segs$speaker <- speaker
    structure(list(data = d, segments = segs),
              class = "whisper_transcription")
}

# Both shapes refuse, and both name the argument that fixes it.
expect_error(whisper_to_ass(tokenless(), tempfile(fileext = ".ass")),
             "karaoke = FALSE")
expect_error(
    whisper_to_ass(tokenless(c("HOUSTON", "ARMSTRONG")),
                   tempfile(fileext = ".ass")),
    "karaoke = FALSE")

# Only the labelled one mentions speakers. Asserting the absence is the
# point: the note used to be appended unconditionally, so a test that only
# checked the labelled case passed without any detection happening.
expect_error(
    whisper_to_ass(tokenless(c("HOUSTON", "ARMSTRONG")),
                   tempfile(fileext = ".ass")),
    "carries speaker labels")

plain_err <- tryCatch(
    whisper_to_ass(tokenless(), tempfile(fileext = ".ass")),
    error = function(e) conditionMessage(e))
expect_false(grepl("speaker", plain_err))
expect_false(grepl("diariz", plain_err))

# ---- has_speaker_labels() ----
# Shape-based, not provider-based: this package takes input from several
# transcribers and diarization is not one vendor's feature.

hsl <- subtitles:::has_speaker_labels

expect_true(hsl(tokenless(c("HOUSTON", "ARMSTRONG"))))
expect_false(hsl(tokenless()))

# A speaker column present but empty is not labelled input. This guards a
# malformed or hand-assembled object, not partial matching: a provider that
# cannot match a speaker to a reference gives it a generic label like "A"
# rather than nothing.
expect_false(hsl(tokenless(c(NA, NA))))
expect_false(hsl(tokenless(c("", ""))))
expect_true(hsl(tokenless(c("HOUSTON", NA))))

# Labels on data rather than segments count too.
on_data <- tokenless()
on_data$segments <- NULL
on_data$data$speaker <- c("HOUSTON", "ARMSTRONG")
expect_true(hsl(on_data))

expect_false(hsl(NULL))
expect_false(hsl(list()))
expect_false(hsl("not a transcription"))

unlink(c(f, fp, fs, fm, fn))
