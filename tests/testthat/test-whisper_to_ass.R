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

test_that("whisper_to_ass creates valid ASS file with karaoke", {
  mock <- create_mock_whisper_with_tokens()
  tmp <- tempfile(fileext = ".ass")
  on.exit(unlink(tmp), add = TRUE)

  result <- whisper_to_ass(mock, tmp, karaoke = TRUE)

  # Check return value
  expect_identical(result, tmp)

  # Check file exists
  expect_true(file.exists(tmp))

  # Check file contents
  lines <- readLines(tmp)

  # Should have ASS header sections
  expect_true(any(grepl("\\[Script Info\\]", lines)))
  expect_true(any(grepl("\\[V4\\+ Styles\\]", lines)))
  expect_true(any(grepl("\\[Events\\]", lines)))

  # Should have dialogue lines
  dialogue_lines <- grep("^Dialogue:", lines, value = TRUE)
  expect_equal(length(dialogue_lines), 2)  # Two segments

  # Check karaoke syntax (\\k tags)
  expect_true(any(grepl("\\\\k", lines)))
})

test_that("whisper_to_ass creates valid ASS file without karaoke", {
  mock <- create_mock_whisper_with_tokens()
  tmp <- tempfile(fileext = ".ass")
  on.exit(unlink(tmp), add = TRUE)

  result <- whisper_to_ass(mock, tmp, karaoke = FALSE)

  # Check return value
  expect_identical(result, tmp)

  # Check file exists
  expect_true(file.exists(tmp))

  # Check file contents
  lines <- readLines(tmp)

  # Should have dialogue lines
  dialogue_lines <- grep("^Dialogue:", lines, value = TRUE)
  expect_equal(length(dialogue_lines), 2)  # Two segments

  # Should NOT have karaoke syntax
  expect_false(any(grepl("\\\\k", lines)))

  # Should have plain text
  expect_true(any(grepl("Hello world", lines)))
  expect_true(any(grepl("This is a test", lines)))
})

test_that("whisper_to_ass returns invisibly", {
  mock <- create_mock_whisper_with_tokens()
  tmp <- tempfile(fileext = ".ass")
  on.exit(unlink(tmp), add = TRUE)

  expect_invisible(whisper_to_ass(mock, tmp))
})

test_that("whisper_to_ass rejects non-whisper objects", {
  not_whisper <- list(data = data.frame(from = "00:00:01.000"))

  expect_error(
    whisper_to_ass(not_whisper, tempfile()),
    "whisper_transcription"
  )
})

test_that("whisper_to_ass default karaoke is TRUE", {
  mock <- create_mock_whisper_with_tokens()
  tmp <- tempfile(fileext = ".ass")
  on.exit(unlink(tmp), add = TRUE)

  # Call without karaoke parameter
  whisper_to_ass(mock, tmp)

  lines <- readLines(tmp)
  # Should have karaoke syntax by default
  expect_true(any(grepl("\\\\k", lines)))
})

test_that("whisper_to_ass handles single segment", {
  mock <- structure(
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

  tmp <- tempfile(fileext = ".ass")
  on.exit(unlink(tmp), add = TRUE)

  whisper_to_ass(mock, tmp)
  lines <- readLines(tmp)

  dialogue_lines <- grep("^Dialogue:", lines, value = TRUE)
  expect_equal(length(dialogue_lines), 1)
})
