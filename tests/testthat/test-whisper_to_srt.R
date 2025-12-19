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

test_that("whisper_to_srt creates valid SRT file", {
  mock <- create_mock_whisper()
  tmp <- tempfile(fileext = ".srt")
  on.exit(unlink(tmp), add = TRUE)

  result <- whisper_to_srt(mock, tmp)

  # Check return value
  expect_identical(result, tmp)

  # Check file exists
  expect_true(file.exists(tmp))

  # Check file contents
  lines <- readLines(tmp)
  expect_equal(lines[1], "1")
  expect_equal(lines[2], "00:00:01.000 --> 00:00:05.000")
  expect_equal(lines[3], "Hello world")
  expect_equal(lines[4], "")
  expect_equal(lines[5], "2")
  expect_equal(lines[6], "00:00:05.000 --> 00:00:10.000")
  expect_equal(lines[7], "This is a test")
})

test_that("whisper_to_srt returns invisibly", {
  mock <- create_mock_whisper()
  tmp <- tempfile(fileext = ".srt")
  on.exit(unlink(tmp), add = TRUE)

  # Invisible return doesn't print
  expect_invisible(whisper_to_srt(mock, tmp))
})

test_that("whisper_to_srt rejects non-whisper objects", {
  not_whisper <- list(data = data.frame(from = "00:00:01.000"))

  expect_error(
    whisper_to_srt(not_whisper, tempfile()),
    "whisper_transcription"
  )
})

test_that("whisper_to_srt handles text with whitespace", {
  mock <- structure(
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

  tmp <- tempfile(fileext = ".srt")
  on.exit(unlink(tmp), add = TRUE)

  whisper_to_srt(mock, tmp)
  lines <- readLines(tmp)

  # Should trim whitespace
  expect_equal(lines[3], "Text with spaces")
})

test_that("whisper_to_srt handles single segment", {
  mock <- structure(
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

  tmp <- tempfile(fileext = ".srt")
  on.exit(unlink(tmp), add = TRUE)

  whisper_to_srt(mock, tmp)
  lines <- readLines(tmp)

  expect_equal(lines[1], "1")
  expect_equal(lines[3], "Single")
})
