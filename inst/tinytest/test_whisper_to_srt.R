# Test whisper_to_srt function

# Helper function to create mock whisper transcription
create_mock_whisper <- function() {
  structure(
    list(
      data = data.frame(
        from = c("00:00:01.000", "00:00:05.000"),
        to = c("00:00:05.000", "00:00:10.000"),
        text = c("Hello world", "This is a test"),
        stringsAsFactors = FALSE
      )
    ),
    class = "whisper_transcription"
  )
}

# Test: whisper_to_srt creates valid SRT file
mock <- create_mock_whisper()
tmp <- tempfile(fileext = ".srt")
on.exit(unlink(tmp), add = TRUE)

result <- whisper_to_srt(mock, tmp)

expect_identical(result, tmp)
expect_true(file.exists(tmp))

lines <- readLines(tmp)
expect_equal(lines[1], "1")
expect_equal(lines[2], "00:00:01.000 --> 00:00:05.000")
expect_equal(lines[3], "Hello world")
expect_equal(lines[4], "")
expect_equal(lines[5], "2")
expect_equal(lines[6], "00:00:05.000 --> 00:00:10.000")
expect_equal(lines[7], "This is a test")

# Test: whisper_to_srt rejects non-whisper objects
not_whisper <- list(data = data.frame(from = "00:00:01.000"))
expect_error(whisper_to_srt(not_whisper, tempfile()), pattern = "whisper_transcription")

# Test: whisper_to_srt handles text with whitespace
whitespace_mock <- structure(
  list(
    data = data.frame(
      from = "00:00:01.000",
      to = "00:00:05.000",
      text = "  Text with spaces  ",
      stringsAsFactors = FALSE
    )
  ),
  class = "whisper_transcription"
)

tmp2 <- tempfile(fileext = ".srt")
on.exit(unlink(tmp2), add = TRUE)
whisper_to_srt(whitespace_mock, tmp2)
lines2 <- readLines(tmp2)
expect_equal(lines2[3], "Text with spaces")  # Should trim whitespace

# Test: whisper_to_srt handles single segment
single_mock <- structure(
  list(
    data = data.frame(
      from = "00:00:00.000",
      to = "00:00:01.000",
      text = "Single",
      stringsAsFactors = FALSE
    )
  ),
  class = "whisper_transcription"
)

tmp3 <- tempfile(fileext = ".srt")
on.exit(unlink(tmp3), add = TRUE)
whisper_to_srt(single_mock, tmp3)
lines3 <- readLines(tmp3)
expect_equal(lines3[1], "1")
expect_equal(lines3[3], "Single")
