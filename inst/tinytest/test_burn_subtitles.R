# burn_subtitles(): dry-run command construction, and an at_home real burn-in
# that exercises the system2() shell-out (needs ffmpeg with libass).

# --- dry_run command construction (no ffmpeg needed) -------------------------
vid <- tempfile(fileext = ".mp4"); file.create(vid)
srt <- tempfile(fileext = ".srt"); file.create(srt)
out <- tempfile(fileext = ".mp4")

cmd <- burn_subtitles(vid, srt, out, dry_run = TRUE)
expect_true(is.character(cmd) && length(cmd) == 1L)
expect_true(grepl("^ffmpeg ", cmd))
expect_true(grepl("subtitles=", cmd))
expect_true(grepl("-c:a copy", cmd))
expect_true(grepl("-y", cmd))               # overwrite default

# overwrite = FALSE drops -y
cmd_no <- burn_subtitles(vid, srt, out, overwrite = FALSE, dry_run = TRUE)
expect_false(grepl(" -y ", cmd_no))

# force_style is threaded into the filter
cmd_st <- burn_subtitles(vid, srt, out, style = "FontSize=36", dry_run = TRUE)
expect_true(grepl("force_style='FontSize=36'", cmd_st))

unlink(c(vid, srt))

# --- at_home real burn-in (needs ffmpeg + libass) ---------------------------
if (at_home() && nzchar(Sys.which("ffmpeg"))) {
    old <- options(subtitles.sidecar = FALSE)  # isolate the burn from the sidecar
    on.exit(options(old), add = TRUE)

    vid <- tempfile(fileext = ".mp4")
    # Video + audio, so the -c:a copy passthrough has a stream to copy.
    system2("ffmpeg", shQuote(c("-y", "-f", "lavfi", "-i", "color=c=blue:s=320x240:d=1",
                                "-f", "lavfi", "-i", "sine=frequency=440:duration=1",
                                "-shortest", vid)), stdout = FALSE, stderr = FALSE)
    srt <- tempfile(fileext = ".srt")
    writeLines(c("1", "00:00:00,000 --> 00:00:01,000", "HELLO", ""), srt)
    out <- tempfile(fileext = ".mp4")

    res <- burn_subtitles(vid, srt, out)
    expect_equal(res, normalizePath(out, mustWork = FALSE))
    expect_true(file.exists(out) && file.size(out) > 0)

    unlink(c(vid, srt, out))
}
