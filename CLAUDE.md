Let’s do this deliberately and conservatively, so the package ages well and doesn’t paint you into a corner.

---

## 1. Naming: what the name must signal

Your package must communicate three things immediately:

1. **CLI-first** (FFmpeg is the authority)
2. **Subtitle-focused**, not general video editing
3. **Composable with Whisper**, but not Whisper-specific

Avoid names that imply:

* Full video processing
* FFmpeg reimplementation
* Language-model ownership

### Bad names (for your use case)

* `av.subtitles` → implies `av` backend (incorrect)
* `ffmpegR` → too broad, too heavy
* `whisper.video` → couples layers incorrectly
* `video.captioning` → ambiguous (semantic vs timed)

---

## 2. The right abstraction: “subtitles as artifacts”

Your package is about **creating and rendering subtitle artifacts**:

* Inputs: transcript structures (Whisper, future ASR)
* Outputs: `.srt`, `.ass`, rendered video
* Engine: FFmpeg CLI

That suggests the noun is **subtitles**, not video, not FFmpeg, not Whisper.

---

## 3. Recommended package names (ranked)

### ✅ **`subtitles`** (

**Best possible name**

Why:

* Neutral
* Future-proof
* Does not overspecify backend
* Matches the artifact, not the engine

CRAN-style precedent: `jsonlite`, `xml2`, `curl`

---

### ❌ **`whisper.subtitles`**

Don’t do this.

Why:

* Whisper is an upstream producer, not your domain
* You will want to accept other ASR outputs later

---

## 4. Scope: what this package *is*

Here is a **tight, defensible scope statement** you can reuse verbatim.

> This package provides tools for generating and rendering timed subtitles using the FFmpeg command-line interface. It converts structured transcription outputs (e.g. from Whisper) into standard subtitle formats (SRT, ASS) and orchestrates FFmpeg to burn subtitles into video files.

Key properties:

* Artifact-focused
* CLI-first
* ASR-agnostic
* Honest about FFmpeg

---

## 5. Scope: what this package explicitly is *not*

This is just as important.

### Non-goals (state these explicitly)

* ❌ Video editing framework
* ❌ FFmpeg wrapper replacement
* ❌ Speech-to-text
* ❌ Semantic video captioning
* ❌ GUI tools

This protects you from feature creep and reviewer objections.

---

## 6. Public API surface (minimal, stable)

You already sketched the correct API. Keep it **small and orthogonal**.

### Core functions (exported)

```r
whisper_to_srt(x, file)
whisper_to_ass(x, file, karaoke = TRUE)

burn_subtitles(
  video,
  subtitles,
  output,
  style = NULL,
  overwrite = TRUE
)
```

### Optional future additions (but not now)

```r
normalize_subtitles()
split_lines()
style_presets()
```

Do *not* export FFmpeg argument builders yet. Keep that internal.

---

## 7. Internal design rules (important)

These should guide all future code:

1. **No hidden FFmpeg behavior**
2. **No abstraction over FFmpeg flags**
3. **Errors surface raw stderr**
4. **Files in, files out**
5. **Nothing runs on package load**

If you follow these, CRAN acceptance is straightforward.

---

## 8. DESCRIPTION template (ready to use)

```text
Package: subtitles
Title: Generate and Render Timed Subtitles Using FFmpeg
Description: Tools for generating standard subtitle files (SRT, ASS)
    from structured transcription outputs and rendering them into video
    files using the FFmpeg command-line interface.
SystemRequirements: ffmpeg (>= 5.0), libass
Imports: processx
Suggests: audio.whisper
License: MIT
```

Note the **Suggests**, not Imports, for Whisper. That’s intentional.

---

## 9. README positioning (first paragraph matters)

First paragraph should say this plainly:

> This package orchestrates the FFmpeg command-line interface to generate and render timed subtitles. It is designed to work with transcription outputs from tools such as Whisper, but does not perform speech recognition itself.

This immediately filters the right audience.

---

## 10. My strong recommendation

**Name it `subtitles`**

Keep it:

* Small
* Honest
* CLI-aligned
* Artifact-focused

You are building a **glue package**, and glue packages only succeed when they are humble and precise.

