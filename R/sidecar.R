# sidecar.R
# Call-record sidecars: every asset this package writes gets a JSON record of
# the call that made it, at <output>.json. The record carries the resolved
# request (defaults filled) plus a `media` block describing the artifact as
# delivered -- the request is intent, the media block is what actually landed,
# and downstream tooling should trust the latter. The sidecar rides with the
# file: it survives any downstream bundle or timeline rebuild. Convention
# shared across cornball.ai generation packages (cornball_sidecar schema v1:
# package, version, fn, request, media, elapsed, created).

# Arm a sidecar for the calling function: registers an on.exit hook that, on
# return, writes <output>.json when the output file exists with an mtime at or
# after the call started (i.e. the call actually produced its asset; error
# paths and cache hits write nothing). One line at the top of a public
# generation function:  .sidecar_arm(environment())  -- use the output_arg
# name of the function's output-path argument ("output", "file", ...).
# Users opt out with options(subtitles.sidecar = FALSE).
.sidecar_arm <- function(env, output_arg = "output") {
    if (!isTRUE(getOption("subtitles.sidecar", TRUE))) {
        return(invisible(NULL))
    }
    fn_call <- sys.call(-1)
    if (is.null(fn_call)) {
        fn <- "unknown"
    } else {
        fn <- deparse(fn_call[[1]])
    }
    # do.call() splices the closure itself into the call; a multi-line deparse
    # is the function source, not a name.
    if (length(fn) != 1) {
        fn <- "unknown"
    }
    arg_names <- setdiff(names(formals(sys.function(-1))), "...")
    started <- Sys.time()
    # Splice the function OBJECT into the on.exit call: the hook then needs
    # no name lookup, so it works regardless of the caller's search path.
    expr <- bquote((.(.sidecar_finish))(.(fn), .(output_arg), .(env),
                   .(started), .(arg_names)))
    do.call(on.exit, list(expr, add = TRUE), envir = env)
}

# The on.exit half: snapshot the function's RESOLVED arguments (short atomics
# only -- no raw payloads) and write the record next to the produced asset.
.sidecar_finish <- function(fn, output_arg, env, started, arg_names) {
    out <- tryCatch(get(output_arg, envir = env), error = function(e) NULL)
    ok <- is.character(out) && length(out) == 1 && !is.na(out) &&
    file.exists(out) && file.mtime(out) >= started - 1
    if (!ok) {
        return(invisible(NULL))
    }
    a <- mget(arg_names, envir = env, ifnotfound = list(NULL))
    keep <- vapply(a, function(x) {
        !is.null(x) && is.atomic(x) && !is.raw(x) && length(x) <= 16
    }, logical(1))
    .write_sidecar(out, fn, a[keep], started)
}

# Write the record. A sidecar failure must never break generation.
.write_sidecar <- function(output, fn, request, started = NULL) {
    pkg <- utils::packageName()
    rec <- list(cornball_sidecar = 1L, package = pkg,
                version = as.character(utils::packageVersion(pkg)),
                fn = fn, request = request,
                media = .sidecar_media(output),
                elapsed = if (!is.null(started)) {
            round(as.numeric(difftime(Sys.time(), started, units = "secs")), 2)
        },
                created = format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z"))
    rec <- rec[!vapply(rec, is.null, logical(1))]
    try(jsonlite::write_json(rec, paste0(output, ".json"), auto_unbox = TRUE,
                             pretty = TRUE), silent = TRUE)
    invisible(paste0(output, ".json"))
}

# Facts about the artifact as delivered, by extension. Subtitle files are
# parsed directly; video (burn_subtitles output) is probed with ffprobe when
# available. Must never error: sidecars ride along, they don't gate output.
.sidecar_media <- function(output) {
    ext <- tolower(tools::file_ext(output))
    m <- try(switch(ext, ass = .media_ass(output), srt = .media_srt(output),
                    .media_video(output)), silent = TRUE)
    if (inherits(m, "try-error")) {
        NULL
    } else {
        m
    }
}

.media_ass <- function(output) {
    ev <- grep("^Dialogue:", readLines(output, warn = FALSE), value = TRUE)
    if (!length(ev)) {
        return(list(format = "ass", events = 0L))
    }
    # Field 3 of "Dialogue: layer,start,end,..." -- "H:MM:SS.cs" (centiseconds)
    ends <- vapply(strsplit(ev, ",", fixed = TRUE), `[`, "", 3L)
    secs <- vapply(strsplit(ends, "[:.]"), function(v) {
        as.numeric(v[1]) * 3600 + as.numeric(v[2]) * 60 +
        as.numeric(v[3]) + as.numeric(v[4]) / 100
    }, numeric(1))
    list(format = "ass", events = length(ev), span = round(max(secs), 3))
}

.media_srt <- function(output) {
    cues <- grep(" --> ", readLines(output, warn = FALSE), fixed = TRUE,
                 value = TRUE)
    if (!length(cues)) {
        return(list(format = "srt", events = 0L))
    }
    # "HH:MM:SS,mmm --> HH:MM:SS,mmm" -- take the end stamp
    ends <- sub(",", ".", sub(".* --> ", "", cues), fixed = TRUE)
    secs <- vapply(ends, time_to_seconds, numeric(1), USE.NAMES = FALSE)
    list(format = "srt", events = length(cues), span = round(max(secs), 3))
}

.media_video <- function(output) {
    if (!nzchar(Sys.which("ffprobe"))) {
        return(NULL)
    }
    out <- suppressWarnings(system2("ffprobe", c("-v", "error",
                "-select_streams", "v:0", "-show_entries",
                "stream=width,height,r_frame_rate", "-show_entries",
                "format=duration", "-of", "json", output),
                                    stdout = TRUE, stderr = FALSE))
    j <- jsonlite::fromJSON(paste(out, collapse = ""))
    s <- j$streams
    if (is.null(s) || nrow(s) == 0) {
        return(NULL)
    }
    # No frame count on purpose: container-reported nb_frames can disagree with
    # the decoded count, and an exact decode is too slow for a post-burn hook.
    rate <- as.numeric(strsplit(s$r_frame_rate[1], "/", fixed = TRUE)[[1]])
    m <- list(format = tolower(tools::file_ext(output)),
              fps = round(rate[1] / rate[2], 3),
              width = as.integer(s$width[1]), height = as.integer(s$height[1]),
              duration = suppressWarnings(round(as.numeric(j$format$duration), 3)))
    m[!vapply(m, function(x) is.null(x) || length(x) == 0 || all(is.na(x)),
              logical(1))]
}
