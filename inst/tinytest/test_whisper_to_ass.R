# Test whisper_to_ass function

# Helper function to create mock whisper transcription with tokens
create_mock_whisper_with_tokens <- function() {
  structure(
    list(
      data = data.frame(
        from = c("00:00:01.000", "00:00:05.000"),
        to = c("00:00:05.000", "00:00:10.000"),
        text = c("Hello world", "This is a test"),
        stringsAsFactors = FALSE
      ),
      tokens = data.frame(
        segment = c(1, 1, 2, 2, 2, 2),
        token = c("Hello", "world", "This", "is", "a", "test"),
        token_from = c("00:00:01.000", "00:00:02.000", "00:00:05.000",
                       "00:00:06.000", "00:00:07.000", "00:00:08.000"),
        token_to = c("00:00:02.000", "00:00:05.000", "00:00:06.000",
                     "00:00:07.000", "00:00:08.000", "00:00:10.000"),
        stringsAsFactors = FALSE
      )
    ),
    class = "whisper_transcription"
  )
}

# Test: whisper_to_ass creates valid ASS file with karaoke
mock <- create_mock_whisper_with_tokens()
tmp <- tempfile(fileext = ".ass")
on.exit(unlink(tmp), add = TRUE)

result <- whisper_to_ass(mock, tmp, karaoke = TRUE)

expect_identical(result, tmp)
expect_true(file.exists(tmp))

lines <- readLines(tmp)
expect_true(any(grepl("\\[Script Info\\]", lines)))
expect_true(any(grepl("\\[V4\\+ Styles\\]", lines)))
expect_true(any(grepl("\\[Events\\]", lines)))

dialogue_lines <- grep("^Dialogue:", lines, value = TRUE)
expect_true(length(dialogue_lines) >= 2)  # At least one Dialogue per word
expect_true(any(grepl("HELLO", lines)))  # Word-by-word rendering

# Test: whisper_to_ass creates valid ASS file without karaoke
tmp2 <- tempfile(fileext = ".ass")
on.exit(unlink(tmp2), add = TRUE)

result2 <- whisper_to_ass(mock, tmp2, karaoke = FALSE)
expect_identical(result2, tmp2)
expect_true(file.exists(tmp2))

lines2 <- readLines(tmp2)
dialogue_lines2 <- grep("^Dialogue:", lines2, value = TRUE)
expect_equal(length(dialogue_lines2), 2)
expect_false(any(grepl("\\\\k", lines2)))  # No karaoke
expect_true(any(grepl("Hello world", lines2)))
expect_true(any(grepl("This is a test", lines2)))

# Test: whisper_to_ass rejects non-whisper objects
not_whisper <- list(data = data.frame(from = "00:00:01.000"))
expect_error(whisper_to_ass(not_whisper, tempfile()), pattern = "whisper_transcription")

# Test: whisper_to_ass default karaoke is TRUE
tmp3 <- tempfile(fileext = ".ass")
on.exit(unlink(tmp3), add = TRUE)
whisper_to_ass(mock, tmp3)
lines3 <- readLines(tmp3)
expect_true(any(grepl("HELLO", lines3)))  # Word-by-word rendering by default

# Test: whisper_to_ass handles single segment
single_mock <- structure(
  list(
    data = data.frame(
      from = "00:00:00.000",
      to = "00:00:01.000",
      text = "Single",
      stringsAsFactors = FALSE
    ),
    tokens = data.frame(
      segment = 1,
      token = "Single",
      token_from = "00:00:00.000",
      token_to = "00:00:01.000",
      stringsAsFactors = FALSE
    )
  ),
  class = "whisper_transcription"
)

tmp4 <- tempfile(fileext = ".ass")
on.exit(unlink(tmp4), add = TRUE)
whisper_to_ass(single_mock, tmp4)
lines4 <- readLines(tmp4)
dialogue_lines4 <- grep("^Dialogue:", lines4, value = TRUE)
expect_equal(length(dialogue_lines4), 1)
