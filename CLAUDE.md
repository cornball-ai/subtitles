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


---
Here’s a **clean, actionable checklist** for what to put into the **`subtitles`** package tomorrow, distilled from everything we just learned. This is ordered from **must-have (stability)** to **nice-to-have (polish)**, and scoped so the package stays small and honest.

---

# 1. Core fixes that must be baked in (non-negotiable)

These are not features — they are **correctness requirements**.

## 1.1 Always emit `PlayResX` / `PlayResY`

**Why:** ASS without PlayRes silently renders off-screen.

* Add to `whisper_to_ass()`:

  * Default to video resolution if known
  * Otherwise accept `playres = c(x, y)`
  * Never write ASS without it

```ini
[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1080
```

---

## 1.2 Never emit zero-length karaoke tokens

**Why:** `\k0` causes libass to render *nothing* with no error.

* Enforce minimum duration:

```r
durations[durations < 1] <- 1
```

This single line prevents a catastrophic silent failure.

---

## 1.3 Dialogue margins must override style margins

**Why:** Shorts UI will cover captions otherwise.

* Always emit explicit margins in `Dialogue:` lines
* Do **not** rely on style margins

```ass
Dialogue: ...,Default,,40,40,80,,Text
```

---

## 1.4 Safe path handling in `burn_subtitles()`

**Why:** FFmpeg fails silently on unquoted paths.

* Normalize + quote subtitle paths
* Use `error_on_status = FALSE`
* Surface stderr on failure

---

# 2. First-class presets (this is your value)

These should be **simple, opinionated presets**, not a styling DSL.

## 2.1 `preset = "shorts"` (default)

Encodes everything we tuned tonight:

* FontSize ~56
* Outline 3
* Shadow 1
* Bottom margin ~80
* Alignment bottom-center
* 1080×1080 PlayRes (or 9:16 option)

Users should not need to think.

## 2.2 Optional `preset = "horizontal"`

Smaller font, tighter margins, 16:9 assumptions.

---

# 3. Text layout (what fixed your “no line breaks” issue)

## 3.1 Line breaking at generation time

Add to `whisper_to_ass()`:

* `max_chars_per_line`
* Default ~22 for Shorts
* Hard cap at 2–3 lines

Use `\N` explicitly — never rely on auto-wrap.

---

## 3.2 Token-aware wrapping (not tonight, but soon)

Later improvement:

* Wrap on token boundaries
* Avoid breaking mid-word
* Keep punctuation with words

But **basic `strwrap()` is fine for v1**.

---

# 4. Karaoke support (explicitly optional)

## 4.1 `karaoke = FALSE` by default

Given the failure mode, karaoke must be opt-in.

## 4.2 Karaoke guardrails

When enabled:

* Enforce min duration
* Strip punctuation-only tokens
* Normalize spacing
* Optionally color-highlight active word

If karaoke fails, **fail loudly**, don’t render nothing.

---

# 5. Defensive validation (saves hours of debugging)

Add a lightweight validator:

```r
validate_ass(x)
```

Checks:

* PlayRes present
* At least one Dialogue line
* No `\k0`
* Margins set
* Style exists

Warn, don’t stop — except for fatal cases.

---

# 6. CLI-first transparency (package philosophy)

These are *documentation* requirements, but important.

## 6.1 Always show the FFmpeg command

Option like:

```r
burn_subtitles(..., dry_run = TRUE)
```

Returns the exact command string.

## 6.2 Clear README statements

Explicitly say:

* FFmpeg CLI is the source of truth
* ASS is written deliberately
* This package orchestrates, not abstracts

---

# 7. Public API (keep it small)

You already landed on the right surface:

```r
whisper_to_srt(x, file)

whisper_to_ass(
  x,
  file,
  preset = "shorts",
  karaoke = FALSE,
  playres = c(1080, 1080),
  max_chars_per_line = 22
)

burn_subtitles(
  video,
  subtitles,
  output,
  overwrite = TRUE
)
```

Everything else stays internal.

---

# 8. Explicit non-goals (write these down)

Put this in the README so you don’t get feature creep:

* ❌ Speech recognition
* ❌ Full FFmpeg wrapper
* ❌ Semantic captioning
* ❌ GUI tools
* ❌ Auto font installation

---

# 9. Tests you should add immediately

Even a few will pay off:

* ASS includes PlayRes
* No `\k0` ever emitted
* Dialogue margins present
* Line breaks inserted
* Karaoke off → text still renders

You already found the bugs — lock them out.

---

# 10. The mental model to keep

> **ASS is not forgiving.**
> If something is missing, libass will quietly render nothing.

Your package’s job is to **never emit broken ASS**.

---

## TL;DR — Tomorrow’s priorities

If you only do five things:

1. Always write `PlayResX/Y`
2. Clamp karaoke durations ≥ 1
3. Emit Dialogue margins explicitly
4. Insert line breaks with `\N`
5. Ship a `preset = "shorts"`

Everything else is refinement.

You did the hard part tonight by discovering the failure modes.
Tomorrow is just codifying them cleanly.

