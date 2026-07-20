# CRAN Submission Comments

## Test environments

* Local: Ubuntu 24.04.4 LTS, R 4.6.0
* GitHub Actions (r-ci): ubuntu-latest, macos-latest

## R CMD check results

0 errors | 0 warnings | 1 note

* The only NOTE is "New submission": this is the initial CRAN submission for
  the `subtitles` package (version 0.1.1).

## Submission notes

### System requirements

The package invokes the FFmpeg command-line tools (`ffmpeg`, plus `ffprobe`
when available), declared in `SystemRequirements`. The package does not
bundle or attempt to install FFmpeg. Invocations go through
`processx::run()` / `system2()` and FFmpeg errors surface directly.

### Examples

All examples are wrapped in `\dontrun{}` because they require an external
FFmpeg binary on the PATH and transcription objects produced by external
speech-to-text tooling.

### Tests

Tests use `tinytest`, write only to `tempdir()`, and do not invoke FFmpeg.

### File output

The exported writer functions create the user-requested output file plus a
JSON call-record next to it (`<output>.json`). This is documented in each
function's `\value` section and can be disabled with
`options(subtitles.sidecar = FALSE)`.

## Downstream dependencies

None (initial release).
