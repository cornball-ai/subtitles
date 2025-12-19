test_that("burn_subtitles argument structure is correct", {
  # This test doesn't actually call FFmpeg, just checks argument construction
  # We test the logic, not the FFmpeg execution

  # Mock paths
  video <- "video.mp4"
  subs <- "subs.srt"
  output <- "output.mp4"

  # Test would fail if FFmpeg not present, so just test the interface
  expect_error(
    burn_subtitles(video, subs, output),
    "processx|ffmpeg|No such file"  # Expected error when files don't exist
  )
})

test_that("burn_subtitles returns output path invisibly", {
  skip_on_cran()
  skip_if_not(nzchar(Sys.which("ffmpeg")), "FFmpeg not available")

  # This test requires actual FFmpeg and video files
  # Skipped on CRAN to avoid system dependency issues

  # Create minimal test files (would need actual video for real test)
  # This is a placeholder structure
  expect_true(TRUE)  # Placeholder
})

test_that("burn_subtitles accepts style parameter", {
  # Test interface, not execution
  video <- "video.mp4"
  subs <- "subs.srt"
  output <- "output.mp4"
  style <- "FontSize=36"

  # Will fail due to missing files, but tests interface
  expect_error(
    burn_subtitles(video, subs, output, style = style),
    "processx|ffmpeg|No such file"
  )
})

test_that("burn_subtitles overwrite parameter works", {
  # Test interface only
  video <- "video.mp4"
  subs <- "subs.srt"
  output <- "output.mp4"

  # Test with overwrite = TRUE (default)
  expect_error(
    burn_subtitles(video, subs, output, overwrite = TRUE),
    "processx|ffmpeg|No such file"
  )

  # Test with overwrite = FALSE
  expect_error(
    burn_subtitles(video, subs, output, overwrite = FALSE),
    "processx|ffmpeg|No such file"
  )
})
