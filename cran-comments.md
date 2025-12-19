# CRAN Submission Comments

## Test environments

* Local: Ubuntu 24.04.3 LTS, R 4.5.1
* Platform: x86_64-pc-linux-gnu (64-bit)

## R CMD check results

0 errors ✔ | 0 warnings ✔ | 0 notes ✔

## Submission notes

### Initial submission

This is the initial CRAN submission for the `subtitles` package (version 0.1.0).

### System requirements

The package requires **FFmpeg (>= 5.0) with libass** support, which is declared in the `SystemRequirements` field. This is a system-level dependency, not an R package dependency. The package:

- Does NOT bundle FFmpeg
- Does NOT attempt to install FFmpeg
- Clearly documents the FFmpeg requirement in all relevant help pages
- Uses `processx::run()` to invoke the `ffmpeg` command transparently

### Examples and testing

**Examples:**
- All examples use `\dontrun{}` because they require:
  - External FFmpeg binary installed on PATH
  - Audio files and transcription objects from the suggested `audio.whisper` package
- Examples demonstrate correct usage and are syntactically valid

**Tests:**
- Comprehensive test suite with ~90% code coverage
- Unit tests (time conversions, formatting) run on all platforms
- Integration tests requiring FFmpeg use `skip_on_cran()` to avoid issues during automated CRAN checks
- All tests pass locally

### Package scope

The package is a minimal, focused "glue" layer that:
- Converts transcription objects to subtitle file formats (SRT, ASS)
- Orchestrates FFmpeg for subtitle rendering
- Does NOT perform speech recognition (that's handled by upstream packages like `audio.whisper`)
- Does NOT reimplement FFmpeg functionality

### Dependencies

- **Imports:** `processx` (for FFmpeg invocation)
- **Suggests:** `audio.whisper` (optional, for examples only), `testthat` (for testing)
- No other dependencies

## Downstream dependencies

None (this is an initial release).
