test_that("time_to_seconds parses HH:MM:SS.mmm correctly", {
  expect_equal(subtitles:::time_to_seconds("00:00:01.500"), 1.5)
  expect_equal(subtitles:::time_to_seconds("00:00:05.000"), 5.0)
  expect_equal(subtitles:::time_to_seconds("01:00:00.000"), 3600.0)
  expect_equal(subtitles:::time_to_seconds("01:30:45.500"), 5445.5)
  expect_equal(subtitles:::time_to_seconds("00:00:00.001"), 0.001)
})

test_that("seconds_to_ass formats correctly", {
  expect_equal(subtitles:::seconds_to_ass(1.5), "0:00:01.50")
  expect_equal(subtitles:::seconds_to_ass(5400), "1:30:00.00")
  expect_equal(subtitles:::seconds_to_ass(0), "0:00:00.00")
  expect_equal(subtitles:::seconds_to_ass(3661.25), "1:01:01.25")
})

test_that("seconds_to_cs converts to centiseconds", {
  expect_equal(subtitles:::seconds_to_cs(1.5), 150)
  expect_equal(subtitles:::seconds_to_cs(0.001), 0)
  expect_equal(subtitles:::seconds_to_cs(0.01), 1)
  expect_equal(subtitles:::seconds_to_cs(10.555), 1056)
})

test_that("rtrim removes trailing spaces", {
  expect_equal(subtitles:::rtrim("hello  "), "hello")
  expect_equal(subtitles:::rtrim("hello"), "hello")
  expect_equal(subtitles:::rtrim("  hello  "), "  hello")
})

test_that("ass_header generates valid ASS header", {
  header <- subtitles:::ass_header()
  expect_true(is.character(header))
  expect_true(length(header) > 0)
  expect_true(any(grepl("\\[Script Info\\]", header)))
  expect_true(any(grepl("\\[V4\\+ Styles\\]", header)))
  expect_true(any(grepl("\\[Events\\]", header)))
})

test_that("insert_newline wraps long strings", {
  short_text <- "Short"
  expect_equal(subtitles:::insert_newline(short_text, 55), short_text)

  long_text <- paste(rep("word", 20), collapse = " ")
  result <- subtitles:::insert_newline(long_text, 55)
  expect_true(grepl("\n", result))
})

test_that("tokens_to_karaoke formats karaoke syntax", {
  tokens <- data.frame(
    token = c("Hello", "world"),
    token_from = c("00:00:01.000", "00:00:02.000"),
    token_to = c("00:00:02.000", "00:00:03.000"),
    stringsAsFactors = FALSE
  )

  result <- subtitles:::tokens_to_karaoke(tokens)
  expect_true(is.character(result))
  expect_true(grepl("^\\{", result))
  expect_true(grepl("\\}$", result))
  expect_true(grepl("\\\\k", result))
})
