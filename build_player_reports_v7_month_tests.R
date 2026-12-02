# ============================================================
# POWER PROSPECTS USA | AUTOMATED MONTHLY HITTING REPORTS — v7 (combined switch-hitter reports)
# Rapsodo CSV -> styled DOCX -> native editable GOOGLE DOC
# ============================================================
# Run from an RStudio Project containing the three files in this folder.
# FIRST RUN: install.packages(c("tidyverse", "lubridate", "officer",
#                             "flextable", "patchwork", "googledrive"))
# The first GOOGLE_UPLOAD=TRUE run opens an RStudio browser authentication
# flow. This is separate from Google Drive access within ChatGPT.

library(tidyverse)
library(lubridate)


# ----------------------- USER SETTINGS -----------------------
REPORT_MONTH <- "2026-11"            # YYYY-MM
PLAYER_IDS <- c("ale_herr","eli_spir","ant_meji","yad_sanc","luc_lane","geo_fais","ada_coll","seb_barr")             # Use your INTERNAL player_id, NULL = all
# TRUE opens the analysis path. FALSE runs the original v7 reporting path.
COMPARE_MONTHS_ONLY <- FALSE
COMPARISON_BASELINE_START <- "2026-08"  # Include all months from here through the month before REPORT_MONTH
MIN_COMPARISON_DATES <- 2L         # Minimum usable dates per period and metric for a test
if (!COMPARE_MONTHS_ONLY) {
  library(officer)
  library(flextable)
  library(patchwork)
}
GOOGLE_UPLOAD <- TRUE             # Set TRUE to create native Docs after local preview
COMBINE_SWITCH_HITTERS <- TRUE    # One report for players with both Left and Right data
GOOGLE_OAUTH_JSON <- Sys.getenv("POWERPROSPECTS_GOOGLE_OAUTH_JSON", unset = "")
GOOGLE_DRIVE_FOLDER_ID <- "1VQ0H9RLttGVsRxopS15msX6np1FTECSm" # Project folder created in your Drive
OUTPUT_ROOT <- "outputs"
EV_REFERENCE_FILE <- "ev_reference.csv"  # Editable age-reference table
COVER_LOGO_FILE <- file.path("assets", "pp_logo.jpg")
REPORT_AUTHOR <- "Anderson Adler"  # Cover-page byline
# FALSE reproduces source-file reports, even if exports contain earlier months.
# TRUE enforces true calendar months. Use TRUE for new reporting periods.
STRICT_CALENDAR_MONTH <- FALSE

# Internal IDs in players.csv (e.g. ale_herr) are YOUR identifiers, independent
# of Rapsodo IDs and the "Test Hitting - LHH/RHH" name on raw CSVs.
# The manifest identifies which file and batting side belong to each player.

# Colors match a restrained navy/red Power Prospects palette.
NAVY <- "#15355B"
RED <- "#C92436"
PALE <- "#F2F5F9"
INK <- "#152235"
GREY <- "#6F7C8B"
GOOD <- "#167347"
BAD <- "#BD3040"
NEUTRAL <- "#667588"

# Interpret desirability carefully: not every higher percentage is better.
# Customize 'better' for a particular development goal: higher/lower/neutral.
metric_spec <- tribble(
  ~metric,        ~label,                  ~unit, ~digits, ~better,   ~group,
  "AvgEV",        "Average exit velocity", "mph",   1, "higher", "power",
  "MaxEV",        "Maximum exit velocity", "mph",   1, "higher", "power",
  "UpperEV",      "90th-percentile EV",   "mph",   1, "higher", "power",
  "MaxDistance",  "Maximum distance",    "ft",    0, "higher", "power",
  "AvgLA",        "Average launch angle", "deg",   1, "neutral","power",
  "GB",           "Ground balls",         "pp",    1, "lower",  "rates",
  "LD",           "Line drives",          "pp",    1, "higher", "rates",
  "FB",           "Fly balls",            "pp",    1, "neutral","rates",
  "PopUp",        "Pop-ups",              "pp",    1, "lower",  "rates",
  "HardHit",      "Hard-hit balls",       "pp",    1, "higher", "rates",
  "BackspinRate", "Backspin",             "pp",    1, "higher", "rates",
  "Pull",         "Pull field",           "pp",    1, "neutral","rates",
  "Middle",       "Middle field",         "pp",    1, "neutral","rates",
  "Oppo",         "Opposite field",       "pp",    1, "neutral","rates"
)

# ----------------------- FILE HELPERS ------------------------
slug <- function(x) stringr::str_replace_all(
  stringr::str_replace_all(tolower(trimws(x)), "[^a-z0-9]+", "_"), "^_|_$", "")

required_packages <- c("tidyverse", "lubridate")
if (!COMPARE_MONTHS_ONLY)
  required_packages <- c(required_packages, "officer", "flextable", "patchwork")
missing_packages <- required_packages[!vapply(required_packages, requireNamespace,
                                             logical(1), quietly = TRUE)]
if (length(missing_packages)) stop("Install required packages: ",
                                   paste(missing_packages, collapse = ", "))

players <- readr::read_csv("players.csv", show_col_types = FALSE)
manifest <- readr::read_csv("sessions_manifest.csv", show_col_types = FALSE)
if (!COMPARE_MONTHS_ONLY) {
  if (!file.exists(EV_REFERENCE_FILE)) stop("Missing EV reference table: ", EV_REFERENCE_FILE)
  if (!file.exists(COVER_LOGO_FILE)) warning("Missing optional cover-page logo: ", COVER_LOGO_FILE)
  ev_reference <- readr::read_csv(EV_REFERENCE_FILE, show_col_types = FALSE)
  stopifnot(identical(names(ev_reference),
                      c("Age group","Typical EV range","Elite EV","Hard-hit threshold")))
}
stopifnot(all(c("player_id", "player_name", "hard_hit_ev") %in% names(players)))
stopifnot(all(c("player_id", "month", "side", "file") %in% names(manifest)))
stopifnot(grepl("^\\d{4}-(0[1-9]|1[0-2])$", REPORT_MONTH))
manifest <- manifest %>%
  mutate(month = as.character(month), side = str_to_title(side),
         file = str_remove_all(str_trim(as.character(file)), '^"+|"+$')) %>%
  filter(!is.na(file), nzchar(file))
if (any(!manifest$side %in% c("Left", "Right"))) {
  stop("Manifest 'side' must contain Left or Right only.")
}
# Never join to the player ID or player name stored inside the raw Rapsodo CSV.
# The user's roster identifier and manifest are authoritative for assignment.
if (anyDuplicated(players$player_id)) stop("players.csv has duplicated internal player_id values")
if (anyNA(players$hard_hit_ev) || any(players$hard_hit_ev <= 0))
  stop("Each player requires a positive hard_hit_ev threshold in players.csv")
unknown_ids <- setdiff(manifest$player_id, players$player_id)
if (length(unknown_ids)) warning("Manifest references internal IDs absent from roster: ",
                                 paste(unknown_ids, collapse=", "))
if (!is.null(PLAYER_IDS)) players <- players %>% filter(player_id %in% PLAYER_IDS)
if (!nrow(players)) stop("No matching players found in players.csv")

dir.create(OUTPUT_ROOT, showWarnings = FALSE, recursive = TRUE)

resolve_file <- function(path) {
  # Relative paths are relative to the RStudio Project working directory.
  path <- path.expand(gsub('^"+|"+$', "", trimws(path)))
  if (!file.exists(path)) stop("Missing Rapsodo CSV: ", path)
  normalizePath(path, mustWork = TRUE)
}

# --------------------- LOAD AND CLEAN ------------------------
# 12-hour axis in minutes: 12:00 = 0, 10:30 = 630, 1:30 = 90.
parse_spin_clock <- function(x) {
  s <- stringr::str_trim(as.character(x))
  good <- !is.na(s) & str_detect(s, "^(0?[1-9]|1[0-2]):[0-5][0-9]$")
  out <- rep(NA_real_, length(s))
  parts <- str_split_fixed(s[good], ":", 2)
  out[good] <- (as.numeric(parts[, 1]) %% 12) * 60 + as.numeric(parts[, 2])
  out
}

# Rapsodo exports begin dates with a weekday: "Sat Aug 29 2026 3:25:23 PM".
# Strip weekday, then parse the calendar part explicitly (otherwise sessions may become NA).
parse_rapsodo_date <- function(x, calendar_dates = FALSE) {
  x <- as.character(x)
  clean <- stringr::str_remove(x, "^[A-Za-z]{3}\\s+")
  # Treat an export's local clock as written when grouping analysis dates.
  tz <- if (calendar_dates) "UTC" else ""
  out <- as.Date(as.POSIXct(clean, format = "%b %d %Y %I:%M:%S %p", tz = tz))
  missing <- which(is.na(out))
  if (length(missing)) {
    fallback <- suppressWarnings(lubridate::parse_date_time(
      x[missing], orders = c("mdy IMS p", "mdy HMS", "ymd HMS", "mdy", "ymd")))
    out[missing] <- as.Date(fallback)
  }
  out
}

read_rapsodo <- function(file, side, calendar_dates = FALSE) {
  df <- readr::read_csv(resolve_file(file), skip = 3,
                        show_col_types = FALSE, name_repair = "unique")
  required <- c("ExitVelocity", "PitchBallVelocity", "LaunchAngle", "Distance",
                "ExitDirection", "Date")
  missing <- setdiff(required, names(df))
  if (length(missing)) stop("Missing CSV columns in ", file, ": ",
                            paste(missing, collapse = ", "))
  for (nm in c("StrikeZoneX", "StrikeZoneY", "SpinDirection")) {
    if (!nm %in% names(df)) df[[nm]] <- NA
  }
  df %>%
    mutate(
      HitterSide = side,
      Date = parse_rapsodo_date(Date, calendar_dates),
      across(all_of(c("ExitVelocity", "PitchBallVelocity", "LaunchAngle",
                      "Distance", "ExitDirection", "StrikeZoneX", "StrikeZoneY")),
             ~ suppressWarnings(as.numeric(.x))),
      AdjDirection = if_else(HitterSide == "Left", -ExitDirection, ExitDirection),
      SpinMinutes = parse_spin_clock(SpinDirection)
    ) %>%
    # Excludes tee/front-toss data, consistent with your prior reporting.
    filter(is.finite(ExitVelocity), ExitVelocity > 0,
           is.finite(PitchBallVelocity), PitchBallVelocity > 0)
}

load_period <- function(target_id, target_month, target_side, analysis = FALSE) {
  rows <- manifest %>% filter(.data$player_id == target_id,
                              .data$month == target_month, .data$side == target_side)
  if (!nrow(rows)) return(tibble())
  data <- if (analysis) {
    purrr::map_dfr(unique(rows$file), function(file) {
      # Exports can use different types for raw columns the comparison never uses.
      read_rapsodo(file, target_side, calendar_dates = TRUE) %>%
        select(Date, ExitVelocity, LaunchAngle, Distance, AdjDirection, SpinMinutes,
               any_of("HitID")) %>%
        mutate(across(any_of("HitID"), as.character))
    })
  } else {
    purrr::map2_dfr(rows$file, rows$side, read_rapsodo)
  }
  if (!nrow(data)) return(data)
  if (!analysis && "HitID" %in% names(data)) {
    # Keep the original v7 report behavior.
    data <- data %>% distinct(HitID, HitterSide, .keep_all = TRUE)
  }
  out_of_month <- is.na(data$Date) | format(data$Date, "%Y-%m") != target_month
  n_bad <- sum(out_of_month)
  if (n_bad) {
    warning(target_id, " / ", target_month, " / ", target_side, ": ",n_bad,
            " rows do not belong to the manifest month (or date missing). ",
            if (analysis || STRICT_CALENDAR_MONTH) "Excluded." else "Retained to reproduce file-batch reports.")
  }
  if (analysis || STRICT_CALENDAR_MONTH) data <- data[!out_of_month, ]
  if (analysis && "HitID" %in% names(data)) {
    # Missing IDs cannot identify duplicates. Keep those swings.
    with_id <- !is.na(data$HitID) & nzchar(trimws(as.character(data$HitID)))
    data <- data[!(with_id & duplicated(data$HitID)), ]
  }
  data
}


# A labelled execution wrapper makes it clear where an error occurs.
with_stage <- function(stage, expr) {
  tryCatch(force(expr), error = function(e) {
    stop("Report stage [", stage, "] failed: ", conditionMessage(e), call. = FALSE)
  })
}

# ----------------- CONSISTENT CLASSIFICATION -----------------
# Dribbler < -10; Ground Ball [-10,6); Low LD [6,15);
# High LD [15,25); Fly Ball [25,50); Pop-up >=50.
classify_ball <- function(la) {
  case_when(
    is.na(la) ~ NA_character_,
    la < -10 ~ "Dribbler",
    la < 6 ~ "Ground Ball",
    la < 15 ~ "Low Line Drive",
    la < 25 ~ "High Line Drive",
    la < 50 ~ "Fly Ball",
    TRUE ~ "Pop Up"
  )
}

safe_mean <- function(x) if (all(is.na(x)) || !length(x)) NA_real_ else mean(x, na.rm = TRUE)
safe_max <- function(x) if (all(is.na(x)) || !length(x)) NA_real_ else max(x, na.rm = TRUE)
safe_q <- function(x) if (all(is.na(x)) || !length(x)) NA_real_ else
  as.numeric(quantile(x, 0.9, na.rm = TRUE))
pct <- function(x) if (all(is.na(x)) || !length(x)) NA_real_ else
  100 * mean(x, na.rm = TRUE)

summarize_hitting <- function(df, hard_hit_ev) {
  if (!nrow(df)) return(tibble())
  la <- df$LaunchAngle
  dir <- df$AdjDirection
  tibble(
    Swings = nrow(df),
    Sessions = if ("Date" %in% names(df)) n_distinct(df$Date, na.rm = TRUE) else NA_integer_,
    AvgEV = safe_mean(df$ExitVelocity),
    MaxEV = safe_max(df$ExitVelocity),
    UpperEV = safe_q(df$ExitVelocity),
    MaxDistance = safe_max(df$Distance),
    AvgLA = safe_mean(la),
    GB = pct(la < 6),                 # Includes all dribblers.
    LD = pct(la >= 6 & la < 25),
    FB = pct(la >= 25 & la < 50),
    PopUp = pct(la >= 50),
    HardHit = pct(df$ExitVelocity >= hard_hit_ev),
    BackspinRate = pct(df$SpinMinutes >= 630 | df$SpinMinutes <= 90),
    Pull = pct(dir < -15),
    Middle = pct(abs(dir) <= 15),
    Oppo = pct(dir > 15)
  )
}

# ---------------- PRIVATE BASELINE COMPARISON ------------
latest_prior_month <- function(id, batting_side) {
  months <- manifest %>%
    filter(.data$player_id == id, .data$side == batting_side, .data$month < REPORT_MONTH) %>%
    arrange(desc(month)) %>%
    pull(month)
  if (length(months)) months[[1]] else NA_character_
}

# Use one observation per date, with the same metric definitions as the report.
comparison_daily_stats <- function(data, hard_hit_ev) {
  if (!nrow(data)) return(tibble())
  # Exclude nonfinite inputs just as missing values for the affected metrics.
  data$LaunchAngle[!is.finite(data$LaunchAngle)] <- NA_real_
  data$AdjDirection[!is.finite(data$AdjDirection)] <- NA_real_
  purrr::map_dfr(split(data, data$Date), summarize_hitting, hard_hit_ev = hard_hit_ev)
}

compare_date_values <- function(current, baseline, min_dates) {
  current <- current[is.finite(current)]
  baseline <- baseline[is.finite(baseline)]
  result <- tibble(
    baseline_dates = length(baseline), current_dates = length(current),
    baseline_estimate = safe_mean(baseline), current_estimate = safe_mean(current),
    change = current_estimate - baseline_estimate,
    ci_95_lower = NA_real_, ci_95_upper = NA_real_, p_value = NA_real_,
    status = "too_few_usable_dates"
  )
  if (min(length(current), length(baseline)) < min_dates) return(result)

  # Welch's two-sided test allows different variances and sample sizes.
  fit <- tryCatch(stats::t.test(current, baseline, conf.level = 0.95),
                  error = function(e) NULL)
  if (is.null(fit) || !all(is.finite(c(fit$conf.int, fit$p.value)))) {
    result$status <- "variation_unavailable"
    return(result)
  }
  result$ci_95_lower <- fit$conf.int[[1]]
  result$ci_95_upper <- fit$conf.int[[2]]
  result$p_value <- fit$p.value
  result$status <- "tested"
  result
}

run_month_comparisons <- function() {
  baseline_start <- COMPARISON_BASELINE_START
  min_dates <- MIN_COMPARISON_DATES
  if (length(baseline_start) != 1L || is.na(baseline_start) ||
      !grepl("^\\d{4}-(0[1-9]|1[0-2])$", baseline_start) ||
      baseline_start >= REPORT_MONTH) {
    stop("COMPARISON_BASELINE_START must be an earlier YYYY-MM than REPORT_MONTH.")
  }
  if (!is.numeric(min_dates) || length(min_dates) != 1L ||
      !is.finite(min_dates) || min_dates < 2 || min_dates != floor(min_dates)) {
    stop("MIN_COMPARISON_DATES must be a whole number of at least 2.")
  }

  month_starts <- seq(as.Date(paste0(baseline_start, "-01")),
                      as.Date(paste0(REPORT_MONTH, "-01")), by = "month")
  baseline_window <- format(head(month_starts, -1L), "%Y-%m")

  # These metrics have directly interpretable daily means or rates.
  metrics <- metric_spec %>% filter(!metric %in% c("MaxEV", "UpperEV", "MaxDistance"))
  candidates <- manifest %>%
    filter(month %in% c(REPORT_MONTH, baseline_window), player_id %in% players$player_id)
  comparisons <- candidates %>%
    distinct(player_id, side) %>%
    left_join(select(players, player_id, player_name, hard_hit_ev), by = "player_id")

  if (!nrow(comparisons)) stop("No matching players have files in the current month or baseline window.")

  output <- purrr::pmap_dfr(comparisons, function(player_id, side, player_name, hard_hit_ev) {
    available_months <- candidates %>%
      filter(.data$player_id == .env$player_id, .data$side == .env$side,
             .data$month %in% baseline_window) %>%
      distinct(month) %>%
      arrange(month) %>%
      pull(month)
    current <- load_period(player_id, REPORT_MONTH, side, analysis = TRUE)
    # Load each manifest month separately so its date checks still apply.
    baseline <- purrr::map_dfr(available_months, function(month) {
      load_period(player_id, month, side, analysis = TRUE)
    })
    months_used <- if (nrow(baseline)) {
      paste(sort(unique(format(baseline$Date, "%Y-%m"))), collapse = ", ")
    } else NA_character_
    current_daily <- comparison_daily_stats(current, hard_hit_ev)
    baseline_daily <- comparison_daily_stats(baseline, hard_hit_ev)

    metrics %>%
      select(metric, label, unit) %>%
      mutate(player_id = .env$player_id, player = player_name, side = .env$side,
             baseline_window_start = first(baseline_window),
             baseline_window_end = last(baseline_window),
             baseline_months_used = months_used, current_month = REPORT_MONTH,
             baseline_swings = nrow(baseline), current_swings = nrow(current),
             minimum_dates_per_period = min_dates) %>%
      bind_cols(purrr::map_dfr(metrics$metric, function(key) {
        # Empty periods have no metric columns. Index safely without warnings.
        compare_date_values(current_daily[[key]], baseline_daily[[key]], min_dates)
      }))
  })

  # Holm adjustment covers all tested metrics and sides for each player.
  # The 95% intervals are individual, unadjusted intervals.
  output %>%
    group_by(player_id) %>%
    mutate(p_value_holm = stats::p.adjust(p_value, method = "holm")) %>%
    ungroup() %>%
    mutate(status = case_when(
      current_swings == 0L & baseline_swings == 0L ~ "no_usable_swings_in_either_period",
      current_swings == 0L ~ "no_usable_current_swings",
      baseline_swings == 0L ~ "no_usable_baseline_swings",
      status == "tested" & p_value_holm < 0.05 & change > 0 ~ "significant_increase",
      status == "tested" & p_value_holm < 0.05 & change < 0 ~ "significant_decrease",
      status == "tested" ~ "no_clear_change",
      TRUE ~ status
    )) %>%
    relocate(player_id, player, side, current_month,
             baseline_window_start, baseline_window_end, baseline_months_used,
             metric, label, unit) %>%
    arrange(player_id, side)
}
# ---------------- MONTH OVER MONTH COMPARE -------------------
unit_label <- function(v, unit, digits) {
  if (is.na(v)) return("—")
  fmt <- formatC(v, format = "f", digits = digits, big.mark = ",")
  switch(unit,
         mph = paste0(fmt, " mph"),
         ft = paste0(fmt, " ft"),
         deg = paste0(fmt, "°"),
         pp = paste0(fmt, "%"), fmt)
}

change_label <- function(delta, unit, digits) {
  if (is.na(delta)) return("—")
  # Force true zero to zero even when sign of a tiny rounded number is negative.
  d <- round(delta, digits)
  if (d == 0) return(paste0(sprintf(paste0("%.", digits, "f"), 0),
                             if (unit == "pp") " pp" else
                             if (unit == "deg") "°" else paste0(" ", unit)))
  num <- sprintf(paste0("%+.", digits, "f"), d)
  if (unit == "pp") paste0(num, " pp") else
    if (unit == "deg") paste0(num, "°") else paste0(num, " ", unit)
}

make_comparison <- function(current, previous, current_title, prior_title) {
  purrr::pmap_dfr(metric_spec, function(metric, label, unit, digits, better, group) {
    now <- if (nrow(current)) current[[metric]][1] else NA_real_
    past <- if (nrow(previous)) previous[[metric]][1] else NA_real_
    delta <- if (is.na(now) || is.na(past)) NA_real_ else now - past
    benefit <- case_when(
      is.na(delta) | abs(delta) < (0.5 * 10^(-digits)) ~ "neutral",
      better == "neutral" ~ "neutral",
      (better == "higher" & delta > 0) | (better == "lower" & delta < 0) ~ "good",
      TRUE ~ "bad"
    )
    tibble(Metric = label, Prior = unit_label(past, unit, digits),
           Current = unit_label(now, unit, digits),
           Change = change_label(delta, unit, digits),
           status = benefit, group = group, raw_delta = delta,
           metric_key = metric)
  }) %>%
    rename(!!prior_title := Prior, !!current_title := Current)
}

# ------------------------- FIGURES ---------------------------
base_theme <- function() {
  theme_void(base_size = 9.2, base_family = "Roboto") +
    theme(plot.background = element_rect(fill = "white", color = NA),
          plot.title = element_text(face = "bold", color = INK, size = 10.5),
          plot.subtitle = element_text(color = GREY, size = 7.6),
          plot.caption = element_text(color = GREY, size = 7),
          legend.position = "bottom",
          legend.title = element_text(size = 7.5),
          legend.text = element_text(size = 7.5),
          legend.key.height = grid::unit(0.11, "in"),
          plot.margin = margin(7, 7, 7, 7))
}

colorbar <- function() guide_colorbar(title.position = "top", title.hjust = 0.5,
                                      barwidth = grid::unit(1.30, "in"),
                                      barheight = grid::unit(0.08, "in"))

empty_figure <- function(title, subtitle) {
  ggplot() + annotate("text", x = 0, y = 0, label = "No usable observations",
                      color = GREY, size = 4) +
    xlim(-1, 1) + ylim(-1, 1) +
    labs(title = title, subtitle = subtitle) + base_theme()
}

make_figures <- function(df, name, month, side) {
  sub <- paste(name, side, format(as.Date(paste0(month, "-01")), "%B %Y"), sep = " • ")
  valid <- df %>% filter(!is.na(ExitVelocity), !is.na(LaunchAngle))
  if (!nrow(valid)) stop("No valid EV / LA data to plot")
  overall <- mean(valid$ExitVelocity)
  zone <- valid %>% filter(is.finite(StrikeZoneX), is.finite(StrikeZoneY)) %>%
    mutate(ZoneCol = case_when(StrikeZoneX < -8.5 ~ 1L,
                               StrikeZoneX < -2.83 ~ 2L,
                               StrikeZoneX < 2.83 ~ 3L,
                               StrikeZoneX <= 8.5 ~ 4L, TRUE ~ 5L),
           ZoneRow = case_when(StrikeZoneY < 18 ~ 1L, StrikeZoneY < 26 ~ 2L,
                               StrikeZoneY < 34 ~ 3L, StrikeZoneY <= 42 ~ 4L,
                               TRUE ~ 5L)) %>%
    group_by(ZoneCol, ZoneRow) %>%
    summarise(AvgEV = mean(ExitVelocity), AvgLA = mean(LaunchAngle),
              Hits = n(), .groups = "drop") %>%
    complete(ZoneCol = 1:5, ZoneRow = 1:5) %>%
    mutate(EVDiff = AvgEV - overall)

  grid_plot <- function(column, label, use_volume = FALSE) {
    if (!nrow(zone)) return(empty_figure(label, sub))
    zone_labels <- if (column == "AvgEV") zone$AvgEV else zone$AvgLA
    zone$Label <- ifelse(is.na(zone_labels), "—", sprintf("%.1f", zone_labels))
    mapfill <- if (use_volume) "Hits" else "EVDiff"
    p <- ggplot(zone, aes(ZoneCol, ZoneRow)) +
      geom_tile(aes(fill = .data[[mapfill]]), width = 1, height = 1,
                color = "#CDD5DF", linewidth = 0.4) +
      geom_text(aes(label = Label), size = 3.9, fontface = "bold",
                family = "Roboto", color = INK) +
      annotate("rect", xmin = 1.5, xmax = 4.5, ymin = 1.5, ymax = 4.5,
               fill = NA, color = NAVY, linewidth = 0.7) +
      coord_fixed(xlim = c(.5, 5.5), ylim = c(.5, 5.5), expand = FALSE) +
      labs(title = label, subtitle = sub, caption = "Blank cells: no recorded contact") +
      base_theme()
    if (use_volume) {
      p + scale_fill_gradient(low = "#FAE2E6", high = RED, na.value = "white",
                              name = "Batted balls") + guides(fill = colorbar())
    } else {
      rng <- suppressWarnings(max(abs(zone$EVDiff), na.rm = TRUE))
      if (!is.finite(rng) || rng == 0) rng <- 1
      p + scale_fill_gradient2(low = "#2A73AB", mid = "white", high = RED,
                                midpoint = 0, limits = c(-rng, rng),
                                na.value = "white", name = "EV vs player avg") +
        guides(fill = colorbar())
    }
  }

  ev <- grid_plot("AvgEV", "AVERAGE EV BY PITCH ZONE")
  la <- grid_plot("AvgLA", "AVERAGE LA BY PITCH ZONE", TRUE)

  angles <- seq(-45, 45, length.out = 150)
  arcs <- purrr::map_dfr(seq(50, 400, 50), function(d)
    tibble(x = d * sin(angles*pi/180), y = d * cos(angles*pi/180), radius = d))
  a <- 90/sqrt(2)
  diamond <- tibble(x = c(0,a,0,-a,0), y = c(0,a,90*sqrt(2),a,0))
  bases <- tibble(x = c(a,0,-a), y = c(a,90*sqrt(2),a))
  labels <- c("Dribbler", "Ground Ball", "Low Line Drive", "High Line Drive", "Fly Ball", "Pop Up")
  cols <- setNames(c("#20934A", "#E7AA27", "#C92436", "#2B9CC8", "#6354BC", "#9663B1"), labels)
  hit <- valid %>% filter(is.finite(Distance), Distance >= 0,
                          is.finite(ExitDirection)) %>%
    mutate(HitType = factor(classify_ball(LaunchAngle), levels = labels),
           x = Distance*sin(ExitDirection*pi/180),
           y = Distance*cos(ExitDirection*pi/180))
  spray <- ggplot() +
    geom_path(data = arcs, aes(x, y, group = radius), color = "#E5E9EF", linewidth = .45) +
    geom_segment(aes(x=0,y=0,xend=-400/sqrt(2),yend=400/sqrt(2)), color = GREY) +
    geom_segment(aes(x=0,y=0,xend=400/sqrt(2),yend=400/sqrt(2)), color = GREY) +
    geom_polygon(data=diamond, aes(x,y), fill=PALE, color=GREY) +
    geom_point(data=bases, aes(x,y), shape=23, fill="white", size=2.6) +
    geom_point(aes(x=0,y=60.5), shape=21, fill="white", size=3.0) +
    geom_point(data=hit, aes(x,y,fill=HitType), shape=21, size=2.8,
               color="white", stroke=.4, alpha=.95) +
    scale_fill_manual(values=cols, drop=FALSE, name=NULL,
                      labels=c("Dribbler", "Ground ball", "Low LD", "High LD", "Fly ball", "Pop-up")) +
    annotate("text", x=0, y=412, label="400 ft", size=2.8,
             family="Roboto", color=GREY) +
    coord_fixed(xlim=c(-300,300), ylim=c(-15,425), expand=FALSE) +
    labs(title="BATTED-BALL SPRAY", subtitle=sub) + base_theme() +
    guides(fill=guide_legend(nrow=2, byrow=TRUE,
                             override.aes=list(size=2.7))) +
    theme(legend.spacing.x=grid::unit(0.10,"cm"))

  # Five equally spaced angular sectors. Use ORIGINAL ExitDirection to plot
  # actual physical field (do not flip sign for left-handed batters).
  angle_edges <- c(-45,-27,-9,9,27,45)
  sector <- purrr::map_dfr(1:5, function(k) {
    alpha <- seq(angle_edges[k], angle_edges[k+1], length.out=60)
    tibble(zone=k, x=c(0,sin(alpha*pi/180),0),
           y=c(0,cos(alpha*pi/180),0))
  })
  vol <- hit %>% mutate(zone=findInterval(ExitDirection, angle_edges,
                                          rightmost.closed=TRUE, all.inside=TRUE)) %>%
    count(zone, name="Hits") %>% complete(zone=1:5, fill=list(Hits=0))
  sector <- left_join(sector, vol, by="zone")
  dots <- vol %>% mutate(theta=(angle_edges[zone]+angle_edges[zone+1])/2,
                         x=.68*sin(theta*pi/180), y=.68*cos(theta*pi/180))
  volume <- ggplot() +
    geom_polygon(data=sector, aes(x,y,group=zone,fill=Hits),
                 color="#CFD6DF", linewidth=.45) +
    geom_point(data=dots,aes(x,y),shape=21,fill="white",color="#CFD6DF",size=8) +
    geom_text(data=dots,aes(x,y,label=Hits),fontface="bold",
              family="Roboto",color=RED,size=3.4) +
    scale_fill_gradient(low="#FCE7EB",high=RED,name="Batted balls") +
    coord_fixed(xlim=c(-.85,.85),ylim=c(-.08,1.08),expand=FALSE) +
    labs(title="DIRECTIONAL HIT VOLUME",subtitle=sub) +
    base_theme() + guides(fill=colorbar())
  list(spray=spray, volume=volume, ev=ev, la=la)
}

export_figures <- function(df, name, month, side, out_dir, prefix) {
  charts <- make_figures(df, name, month, side)
  for (kind in names(charts)) {
    ggsave(file.path(out_dir, paste0(prefix,"_",kind,".png")), charts[[kind]],
           width=3.20, height=3.34, units="in", dpi=360, bg="white")
  }
  panel <- patchwork::wrap_plots(charts$spray, charts$volume,
                                 charts$la, charts$ev, ncol=2)
  panel_path <- file.path(out_dir,paste0(prefix,"_four_figures.png"))
  ggsave(panel_path, panel, width=6.48, height=7.1,
         units="in",dpi=320,bg="white")
  panel_path
}


# ---------------- SWITCH-HITTER GRAPHIC PAGES -----------------
# One panel per page. Each panel has LEFT data in the left column
# and RIGHT data in the right column; the plots are NOT combined.
export_switch_panels <- function(left_df, right_df, name, month, out_dir, prefix) {
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  L <- make_figures(left_df, name, month, "Left")
  R <- make_figures(right_df, name, month, "Right")

  # Page A: batted-ball distribution (one chart per side in each row).
  distribution <- patchwork::wrap_plots(
    L$spray, R$spray,
    L$volume, R$volume,
    ncol = 2, byrow = TRUE
  )

  # Page B: contact quality by pitch location.
  zones <- patchwork::wrap_plots(
    L$la, R$la,
    L$ev, R$ev,
    ncol = 2, byrow = TRUE
  )

  files <- file.path(out_dir, paste0(prefix, c("_distribution.png", "_zones.png")))
  ggplot2::ggsave(files[1], distribution, width = 6.45, height = 6.65,
                  units = "in", dpi = 320, bg = "white")
  ggplot2::ggsave(files[2], zones, width = 6.45, height = 6.65,
                  units = "in", dpi = 320, bg = "white")
  setNames(files, c("distribution", "zones"))
}

# --------------------- STYLED TABLES -------------------------
make_ft <- function(comparison, group_name) {
  # Explicit .env reference prevents dplyr from comparing the group column to itself.
  group_rows <- comparison %>% dplyr::filter(.data$group == .env$group_name)
  tbl <- group_rows %>%
    dplyr::select(-dplyr::all_of(c("status", "group", "raw_delta", "metric_key")))
  stopifnot(ncol(tbl) == 4L)
  ft <- flextable::flextable(tbl)
  ft <- flextable::theme_vanilla(ft)
  ft <- flextable::bg(ft, bg = NAVY, part = "header")
  ft <- flextable::color(ft, color = "white", part = "header")
  ft <- flextable::bold(ft, part = "header")
  ft <- flextable::font(ft, fontname = "Roboto", part = "all")
  ft <- flextable::fontsize(ft, size = 9, part = "body")
  ft <- flextable::fontsize(ft, size = 8.6, part = "header")
  ft <- flextable::padding(ft, padding = 5, part = "all")
  ft <- flextable::align(ft, align = "left", j = 1, part = "all")
  ft <- flextable::align(ft, align = "right", j = 2:4, part = "all")
  ft <- flextable::width(ft, j = 1, width = 2.30)
  ft <- flextable::width(ft, j = 2:3, width = 1.23)
  ft <- flextable::width(ft, j = 4, width = 1.38)
  ft <- flextable::set_table_properties(ft, layout = "fixed")
  # Explicit single-row/single-column updates; no vectorized style recycling.
  for (i in seq_len(nrow(tbl))) {
    if (i %% 2L == 0L)
      ft <- flextable::bg(ft, i = i, j = 1:4, bg = PALE, part = "body")
    hue <- switch(as.character(group_rows$status[[i]]),
                  good = GOOD, bad = BAD, neutral = NEUTRAL, NEUTRAL)
    ft <- flextable::color(ft, i = i, j = 4, color = hue, part = "body")
    ft <- flextable::bold(ft, i = i, j = 4, part = "body")
  }
  ft
}

label_par <- function(text, size, color=NAVY, bold=TRUE) {
  officer::fpar(officer::ftext(text, prop=officer::fp_text(
    font.family="Roboto", font.size=size, bold=bold, color=color)))
}

add_label <- function(doc, value, size, color=NAVY, bold=TRUE) {
  officer::body_add_fpar(doc, label_par(value,size,color,bold))
}

add_cover_page <- function(doc, player, side, pretty_month) {
  # Brand-first cover, modelled on the August/September reports.
  # The data dashboard deliberately begins on the NEXT page.
  doc <- officer::body_add_par(doc, "", style = "Normal")
  doc <- officer::body_add_par(doc, "", style = "Normal")
  if (file.exists(COVER_LOGO_FILE)) {
    logo <- officer::external_img(src = COVER_LOGO_FILE, width = 4.0, height = 3.23)
    doc <- officer::body_add_fpar(doc, officer::fpar(
      logo, fp_p = officer::fp_par(text.align = "center")))
  } else {
    warning("Cover logo not found: ", COVER_LOGO_FILE,
            ". Report will use text-only cover.")
  }
  doc <- officer::body_add_par(doc, "", style = "Normal")
  doc <- officer::body_add_par(doc, "", style = "Normal")
  add_center <- function(doc, text, size, color, bold = FALSE) {
    officer::body_add_fpar(doc, officer::fpar(
      officer::ftext(text, prop = officer::fp_text(
        font.family = "Roboto", font.size = size, bold = bold, color = color)),
      fp_p = officer::fp_par(text.align = "center")))
  }
  doc <- add_center(doc, "MONTHLY PLAYER DEVELOPMENT REPORT", 14, NAVY, TRUE)
  doc <- add_center(doc, player$player_name[[1]], 23, INK, TRUE)
  doc <- add_center(doc, paste(toupper(pretty_month), "•", toupper(side), "HITTING"), 11, RED, TRUE)
  doc <- officer::body_add_par(doc, "", style = "Normal")
  doc <- add_center(doc, paste("Prepared by:", REPORT_AUTHOR), 10, GREY)
  doc <- add_center(doc, "Power Prospects USA", 10, GREY)
  officer::body_add_break(doc)
}

# Compact footer for report pages; intentionally blank on the cover.
# Page numbers are Word PAGE fields, not hard-coded numbers.
add_report_footer <- function(doc, player_name) {
  footer_text <- officer::fp_text_lite(
    font.family = "Roboto", font.size = 8, color = GREY
  )
  footer_body <- officer::block_list(
    officer::fpar(
      officer::ftext(
        paste0("POWER PROSPECTS USA  |  ", toupper(player_name), "     "),
        prop = footer_text
      ),
      officer::run_word_field(field = "PAGE", prop = footer_text),
      fp_p = officer::fp_par(
        text.align = "right",
        padding.top = 5,
        border.top = officer::fp_border(color = "#D8DFE6", width = 0.6)
      )
    )
  )
  cover_footer <- officer::block_list(officer::fpar(""))
  officer::body_set_default_section(
    doc,
    officer::prop_section(
      footer_default = footer_body,
      footer_first = cover_footer
    )
  )
}

build_docx <- function(player, side, current, previous, comparison,
                       month, prior_month, panel_path, docx_path,
                       prior_mismatch = 0L, current_mismatch = 0L,
                       switch_data = NULL, paired_panels = NULL) {
  switch_mode <- !is.null(switch_data)
  if (switch_mode) {
    if (!all(c("Left", "Right") %in% names(switch_data))) {
      stop("A combined report needs valid Left and Right datasets.")
    }
    if (length(paired_panels) != 2L || any(!file.exists(paired_panels))) {
      stop("The combined switch-hitter figure panels are missing.")
    }
  }
  name <- player$player_name[[1]]
  pretty_month <- format(as.Date(paste0(month,"-01")), "%B %Y")
  pretty_prior <- if (is.na(prior_month)) "Previous" else
    format(as.Date(paste0(prior_month,"-01")), "%b %Y")

  doc <- officer::read_docx()
  # Set Roboto across the underlying Word styles and tables.
  doc <- officer::set_doc_properties(doc, title=paste0(name," - ",pretty_month," - Monthly Hitting Report",
                                     if (switch_mode) " (Switch Hitter)" else ""))
  # Apply a different first-page footer so the branded cover stays clean.
  doc <- add_report_footer(doc, name)
  # PAGE 1: branded title page. Data and figure pages follow.
  doc <- add_cover_page(doc, player,
                        if (switch_mode) "Switch" else side, pretty_month)
  # Exactly one dashboard per batting side.
  # For a switch hitter, the LHH page precedes the RHH page.
  report_sides <- if (switch_mode) c("Left", "Right") else side
  for (data_side in report_sides) {
    if (switch_mode) {
      d <- switch_data[[data_side]]
      current <- d$current
      previous <- d$previous
      comparison <- d$comparison
      prior_month <- d$prior_month
      prior_mismatch <- d$prior_mismatch
      current_mismatch <- d$current_mismatch
      if (data_side != "Left") doc <- officer::body_add_break(doc)
    }
    side <- data_side
    pretty_prior <- if (is.na(prior_month)) "Previous" else
      format(as.Date(paste0(prior_month, "-01")), "%b %Y")
  # PAGE 2: quantitative dashboard only
  doc <- add_label(doc,"POWER PROSPECTS   /   PLAYER DEVELOPMENT",10,NAVY)
  doc <- add_label(doc,paste0(name,"  |  ",side,"-handed hitting"),19,INK)
  doc <- add_label(doc,paste0("MONTHLY HITTING REPORT   •   ",toupper(pretty_month)),10,RED)
  doc <- officer::body_add_par(doc, "", style="Normal")
  meta <- paste0("Internal ID: ",player$player_id[[1]],
                 "     •     Recorded swings: ",current$Swings[[1]],
                 "     •     Session dates: ",current$Sessions[[1]],
                 "     •     Hard-hit threshold: ",player$hard_hit_ev[[1]]," mph")
  doc <- add_label(doc,meta,9,GREY,FALSE)
  if (nrow(previous)) {
    previous_line <- paste0("Comparison: ",pretty_prior," (",previous$Swings[[1]],
                            " swings)  →  ",pretty_month," (",current$Swings[[1]]," swings)")
  } else previous_line <- "No earlier session data for this hitting side. Comparison cells are blank."
  doc <- add_label(doc,previous_line,9,GREY,FALSE)
  doc <- officer::body_add_par(doc, "", style="Normal")

  # Scouting / baseball-operations dashboard: four one-glance KPIs.
  # Roboto is used for all typography; numerical data is right-aligned below.
  fmt <- function(x, unit) if (is.na(x)) "—" else paste0(sprintf("%.1f", x),unit)
  kpis <- tibble::tibble(
    `AVG EXIT VELOCITY` = fmt(current$AvgEV[[1]]," mph"),
    `MAX EXIT VELOCITY` = fmt(current$MaxEV[[1]]," mph"),
    `HARD-HIT RATE` = fmt(current$HardHit[[1]],"%"),
    `LINE-DRIVE RATE` = fmt(current$LD[[1]],"%")
  )
  kpi_ft <- flextable::flextable(kpis) %>%
    flextable::theme_vanilla() %>%
    flextable::font(fontname="Roboto",part="all") %>%
    flextable::bg(part="header",bg=PALE) %>%
    flextable::color(part="header",color=GREY) %>%
    flextable::color(part="body",color=NAVY) %>%
    flextable::fontsize(size=7.2,part="header") %>%
    flextable::fontsize(size=14,part="body") %>%
    flextable::bold(part="body") %>%
    flextable::padding(padding=4,part="all") %>%
    flextable::align(align="center",part="all") %>%
    flextable::width(j=1:4,width=1.58) %>%
    flextable::set_table_properties(layout="fixed")
  doc <- flextable::body_add_flextable(doc,kpi_ft)
  doc <- officer::body_add_par(doc, "", style="Normal")
  doc <- add_label(doc,"01   AVERAGES & MAXIMUMS",12,NAVY)
  doc <- flextable::body_add_flextable(doc,make_ft(comparison,"power"))
  doc <- officer::body_add_par(doc, "", style="Normal")
  doc <- add_label(doc,"02   BATTED-BALL & DIRECTIONAL RATES",12,NAVY)
  doc <- flextable::body_add_flextable(doc,make_ft(comparison,"rates"))
  doc <- officer::body_add_par(doc, "", style="Normal")
  doc <- add_label(doc,"GREEN  favorable   •   RED  unfavorable   •   GRAY  context-dependent / no change",8,GREY,FALSE)
  doc <- add_label(doc,"Changes in rates are percentage points (pp), not relative % changes.",8,GREY,FALSE)
  if (nrow(previous) && (current$Swings[[1]] < 30 || previous$Swings[[1]] < 30)) {
    doc <- add_label(doc,"Small-sample caution: one or both months contain fewer than 30 swings.",8,RED,FALSE)
  }
  if (!STRICT_CALENDAR_MONTH && (prior_mismatch > 0 || current_mismatch > 0)) {
    doc <- add_label(doc,paste0("Source-date warning: ", prior_mismatch,
           " prior-period and ",current_mismatch," current-period rows ",
           "fall outside their named months."),8,RED,FALSE)
  }

  }

  # For switch hitters: two graphic pages with LEFT and RIGHT columns.
  if (switch_mode) {
    page_specs <- list(
      list(image = paired_panels[["distribution"]],
           title = "BATTED-BALL DISTRIBUTION  |  LHH vs RHH",
           note = "Row 1: spray charts. Row 2: directional hit volume."),
      list(image = paired_panels[["zones"]],
           title = "CONTACT QUALITY BY PITCH ZONE  |  LHH vs RHH",
           note = "Row 1: launch angle. Row 2: exit velocity. EV colors are relative to each side's own average.")
    )
    for (page in page_specs) {
      doc <- officer::body_add_break(doc)
      doc <- add_label(doc, page$title, 16, INK)
      # Fixed layout guarantees left-side graphics in the left column.
      doc <- add_label(doc, "LEFT COLUMN: LEFT-HANDED  |  RIGHT COLUMN: RIGHT-HANDED", 9, NAVY)
      doc <- officer::body_add_img(doc, src = page$image, width = 6.45, height = 6.65)
      doc <- add_label(doc, page$note, 7.7, GREY, FALSE)
    }
  } else {
    # Single-sided hitters keep the original one-page, four-figure layout.
    doc <- officer::body_add_break(doc)
    doc <- add_label(doc, "VISUAL PERFORMANCE PROFILE", 17, INK)
    doc <- add_label(doc, paste(name, side, pretty_month, sep = "  •  "), 9, GREY, FALSE)
    doc <- officer::body_add_img(doc, src = panel_path, width = 6.48, height = 7.10)
    doc <- add_label(doc, "Figures generated from pitch velocities > 0 mph only.", 8, GREY, FALSE)
  }

  # PAGE 4: user's text, links, screenshots; these are editable in Google Docs.
  doc <- officer::body_add_break(doc)
  doc <- add_label(doc,"COACH'S EVALUATION",17,INK)
  doc <- add_label(doc,"03   OVERALL ASSESSMENT",12,NAVY)
  doc <- add_label(doc,"[Write player summary and contextual observations here.]",10,GREY,FALSE)
  doc <- officer::body_add_par(doc,"",style="Normal")
  doc <- add_label(doc,"04   DATA & VIDEO ANALYSIS",12,NAVY)
  if (switch_mode) {
    doc <- add_label(doc,"LEFT-HANDED HITTING",9,NAVY)
    doc <- add_label(doc,"[Interpret left-handed data and video evidence here.]",10,GREY,FALSE)
    doc <- add_label(doc,"RIGHT-HANDED HITTING",9,NAVY)
    doc <- add_label(doc,"[Interpret right-handed data and video evidence here.]",10,GREY,FALSE)
    doc <- add_label(doc,"CROSS-SIDE DEVELOPMENT",9,NAVY)
    doc <- add_label(doc,"[Compare repeatable patterns and side-specific priorities.]",10,GREY,FALSE)
  } else {
    doc <- add_label(doc,"[Interpret changes, batted-ball patterns and video evidence here.]",10,GREY,FALSE)
  }
  doc <- officer::body_add_par(doc,"",style="Normal")
  doc <- add_label(doc,"05   VIDEO LINKS & SWING IMAGES",12,NAVY)
  doc <- add_label(doc,"[Paste Rapsodo video links, swing clips and swing-sequence images here.]",10,GREY,FALSE)
  doc <- officer::body_add_par(doc,"",style="Normal")
  doc <- add_label(doc,"06   DEVELOPMENT SUGGESTIONS",12,NAVY)
  doc <- add_label(doc,"[Add 2–3 clear, measurable priorities and suggested drills.]",10,GREY,FALSE)

  if (switch_mode) {
    prior_mismatch <- sum(vapply(switch_data, function(x) x$prior_mismatch, numeric(1)))
    current_mismatch <- sum(vapply(switch_data, function(x) x$current_mismatch, numeric(1)))
  }

  # PAGE 5: full glossary and age reference from the original player reports.
  doc <- officer::body_add_break(doc)
  doc <- add_label(doc,"METRIC DEFINITIONS & METHODS",17,INK)
  # These sections retain the metric definitions with revised launch-angle cutoffs
  # and user-supplied development reference ranges.
  doc <- add_label(doc,"PERFORMANCE METRICS",10,NAVY)
  glossary <- c(
    "EV — Exit velocity of a batted ball, in miles per hour (mph).",
    "Avg EV — Arithmetic mean of measured batted-ball exit velocities.",
    "Max EV — Highest measured exit velocity; Max Distance — longest recorded carry (ft).",
    "EV90 — 90th-percentile exit velocity; approximately the upper 10% of EV readings.",
    "LA — Launch angle (degrees) at contact; values below 0° are hit toward the ground.",
    "GB% — Balls hit at LA < 6°, including dribblers below -10°; rate denominator excludes missing LA.",
    "LD% — Batted balls with 6° ≤ LA < 25°; FB% — 25° ≤ LA < 50°; Pop-up% — LA ≥ 50°.",
    paste0("Hard Hit% — Balls with EV ≥ ",player$hard_hit_ev[[1]]," mph for ",name,
           "; this threshold is individualized and may differ from age-chart guidelines."),
    "Spin — Ball spin rate measured in revolutions per minute (rpm).",
    "Spin direction — 12:00 = backspin; 6:00 = topspin; 9:00 = sidespin to third base; 3:00 = sidespin to first base.",
    "Backspin% — Batted balls with clockface spin direction from 10:30 through 1:30 (inclusive).",
    "Pull% — Balls more than 15° toward the pull side; middle and opposite use batter-relative direction.",
    "Middle% — Balls within ±15° of straightaway center; Oppo% — balls more than 15° to the opposite field.",
    "Spray angles — 0° is center; ±45° are foul lines. Rapsodo's physical spray sign is flipped for left-handed batter-relative rates only."
  )
  for (item in glossary) doc <- add_label(doc,item,8.2,INK,FALSE)
  doc <- add_label(doc,"BATTED-BALL CLASSIFICATIONS (UPDATED)",10,NAVY)
  for (item in c(
    "Dribbler: LA < -10°     |     Ground Ball: -10° ≤ LA < 6°",
    "Low Line Drive: 6° ≤ LA < 15°     |     High Line Drive: 15° ≤ LA < 25°",
    "Fly Ball: 25° ≤ LA < 50°     |     Pop Up: LA ≥ 50°"
  )) doc <- add_label(doc,item,8.2,INK,FALSE)
  doc <- add_label(doc,"AGE-BASED EXIT VELOCITY REFERENCE (CUSTOM)",10,NAVY)
  # Reference values are sourced from ev_reference.csv, NOT inferred from the roster.
  age_ref <- ev_reference
  ref_ft <- flextable::flextable(age_ref) %>%
    flextable::theme_vanilla() %>%
    flextable::font(fontname="Roboto",part="all") %>%
    flextable::bg(part="header",bg=NAVY) %>%
    flextable::color(part="header",color="white") %>%
    flextable::bold(part="header") %>%
    flextable::fontsize(size=7.5,part="all") %>%
    flextable::padding(padding=2,part="all") %>%
    flextable::width(j=1,width=1.52) %>%
    flextable::width(j=2:3,width=1.55) %>%
    flextable::width(j=4,width=1.78) %>%
    flextable::bg(j=4,part="body",bg="#FFF0F1") %>%
    flextable::color(j=4,part="body",color=RED) %>%
    flextable::bold(j=4,part="body") %>%
    flextable::set_table_properties(layout="fixed")
  doc <- flextable::body_add_flextable(doc,ref_ft)
  doc <- add_label(doc,paste0("These are internal development reference ranges, not population norms. ",
                    name," uses ",player$hard_hit_ev[[1]],
                    " mph as the individualized hard-hit threshold."),7.5,GREY,FALSE)
  doc <- add_label(doc,"METHOD / DATA NOTES",10,NAVY)
  doc <- add_label(doc,"Only swings with pitch velocity and EV > 0 mph are counted. Rates exclude missing values for their metric. Month comparisons use the same hard-hit threshold in both datasets.
                   The change in average exit velocity is reported descriptively due to limited hitting sessions, so we could not estimate how much the player’s average varies from session to session. 
                   With several sessions under comparable hitting conditions in each period, we would estimate a 95% confidence interval for the change in average exit velocity by resampling entire sessions.",7.5,INK,FALSE)
  if (!STRICT_CALENDAR_MONTH && (prior_mismatch > 0 || current_mismatch > 0))
    doc <- add_label(doc,paste0("File-batch note: ",prior_mismatch,
        " swings in the prior source and ",current_mismatch,
        " in the current source fall outside the labeled months. Set STRICT_CALENDAR_MONTH <- TRUE for calendar-only reports."),7.2,GREY,FALSE)
  print(doc,target=docx_path)
  docx_path
}

# -------------------- GOOGLE DRIVE AUTH ----------------------
# Default: pseudo-OOB with the built-in Tidyverse WEB OAuth client.
# This does not start a localhost httpuv server, and is helpful when httpuv
# cannot be installed on Windows. Requires current googledrive + gargle.
#
# Optional custom Desktop JSON: loopback OAuth (requires httpuv). Only use
# this branch if POWERPROSPECTS_GOOGLE_OAUTH_JSON is explicitly configured.
authenticate_google_drive <- function() {
  needed <- c("googledrive", "gargle")
  missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) {
    stop("Missing Google auth packages: ", paste(missing, collapse = ", "),
         ". Install with install.packages(c('googledrive', 'gargle'), ",
         "repos='https://cloud.r-project.org', type='binary').")
  }
  custom_client <- nzchar(GOOGLE_OAUTH_JSON)
  if (custom_client) {
    client_path <- path.expand(GOOGLE_OAUTH_JSON)
    if (!file.exists(client_path)) stop("OAuth client JSON not found: ", client_path)
    if (!requireNamespace("httpuv", quietly = TRUE)) {
      stop("Your custom Desktop OAuth client uses loopback authentication, ",
           "which needs 'httpuv'. Either install httpuv or unset ",
           "POWERPROSPECTS_GOOGLE_OAUTH_JSON to use the web pseudo-OOB flow.")
    }
    options(gargle_oauth_client_type = "installed", gargle_oob_default = FALSE)
    googledrive::drive_auth_configure(path = client_path)
    message("Google auth: custom Desktop client with localhost callback")
  } else {
    options(gargle_oauth_client_type = "web", gargle_oob_default = TRUE)
    message("Google auth: built-in web client using pseudo-OOB (no httpuv needed)")
  }
  tryCatch(
    googledrive::drive_auth(use_oob = !custom_client),
    error = function(e) stop(
      "Google authorization failed: ", conditionMessage(e), "\n",
      "Check that googledrive/gargle are current and restart RStudio. ",
      "Run source('test_google_drive_auth.R') to isolate auth from reporting. ",
      "On the web-client flow, copy/paste the URL or code as prompted."
    )
  )
  who <- googledrive::drive_user()
  message("Google Drive authorization successful. Signed-in user: ",
          who$email %||% "(email not returned)")
  invisible(TRUE)
}

# A minimal helper so missing email does not accidentally break auth checking.
`%||%` <- function(x, y) if (length(x) == 0 || is.null(x) || is.na(x[1])) y else x[1]

# -------------------- GOOGLE DOC UPLOAD ----------------------
upload_google_doc <- function(docx_path, report_title) {
  if (!GOOGLE_UPLOAD) return(NA_character_)
  if (!file.exists(docx_path)) stop("Local report missing: ", docx_path)
  # Auth is performed once before processing any players (below).
  path_arg <- if (nzchar(GOOGLE_DRIVE_FOLDER_ID))
    googledrive::as_id(GOOGLE_DRIVE_FOLDER_ID) else NULL
  converted <- googledrive::drive_upload(
    media = docx_path,
    path = path_arg,
    name = report_title,
    type = "document",  # Convert DOCX to native, editable Google Doc.
    overwrite = FALSE   # Never overwrite a coach-edited existing document.
  )
  url <- paste0("https://docs.google.com/document/d/", converted$id[[1]], "/edit")
  message("Google Doc created: ", url)
  url
}

if (COMPARE_MONTHS_ONLY) {
  month_comparison <- run_month_comparisons()
  comparison_folder <- file.path(OUTPUT_ROOT, "month_tests")
  dir.create(comparison_folder, recursive = TRUE, showWarnings = FALSE)
  comparison_csv <- file.path(comparison_folder, paste0(REPORT_MONTH, "_month_tests.csv"))
  readr::write_csv(month_comparison, comparison_csv, na = "")
  print(month_comparison %>%
          select(player, side, current_month, baseline_months_used, label, unit,
                 minimum_dates_per_period,
                 current_dates, baseline_dates, current_estimate, baseline_estimate,
                 change, ci_95_lower, ci_95_upper, p_value_holm, status),
        n = Inf, width = Inf)
  message("Saved monthly tests to: ", comparison_csv)
} else {
  # Authenticate EARLY, before expensive table/figure calculations and DOCX
  # generation, so a Google sign-in problem is obvious and easy to isolate.
  if (GOOGLE_UPLOAD) authenticate_google_drive()

  # ------------------ MAIN REPORT PROCESS ----------------------
  # Keep one manifest-driven left/right distinction. Raw Rapsodo profile
  # names ("Test Hitting - LHH/RHH") do not determine player identity.
  mismatch_count <- function(df, month) {
    if (!nrow(df) || is.na(month)) return(0)
    if (!"Date" %in% names(df)) return(as.numeric(nrow(df)))
    sum(is.na(df$Date) | format(df$Date, "%Y-%m") != month)
  }

  results <- list()
  for (k in seq_len(nrow(players))) {
    player <- players[k, ]
    id <- player$player_id[[1]]
    sides <- manifest %>%
      dplyr::filter(.data$player_id == id, .data$month == REPORT_MONTH) %>%
      dplyr::distinct(side) %>% dplyr::pull(side)
    sides <- intersect(c("Left", "Right"), sides)

    if (!length(sides)) {
      message("Skipping ", id, ": no files for ", REPORT_MONTH)
      next
    }

    # Always compute side-specific data, comparisons, tables and figures first.
    side_reports <- list()
    for (side in sides) {
      current_data <- load_period(id, REPORT_MONTH, side)
      if (!nrow(current_data)) {
        message("Skipping ", id, " ", side, ": no usable data")
        next
      }
      prior_month <- latest_prior_month(id, side)
      prior_data <- if (is.na(prior_month)) tibble::tibble() else
        load_period(id, prior_month, side)

      now_stats <- summarize_hitting(current_data, player$hard_hit_ev[[1]])
      prior_stats <- summarize_hitting(prior_data, player$hard_hit_ev[[1]])
      current_title <- format(as.Date(paste0(REPORT_MONTH, "-01")), "%b %Y")
      prior_title <- if (is.na(prior_month)) "Prior month" else
        format(as.Date(paste0(prior_month, "-01")), "%b %Y")
      comparison <- make_comparison(now_stats, prior_stats, current_title, prior_title)

      out_dir <- file.path(OUTPUT_ROOT, slug(id), REPORT_MONTH, slug(side))
      figures_dir <- file.path(out_dir, "figures")
      dir.create(figures_dir, recursive = TRUE, showWarnings = FALSE)
      prefix <- paste(slug(id), gsub("-", "", REPORT_MONTH), slug(side), sep = "_")

      readr::write_csv(
        comparison %>% dplyr::select(-status, -group, -raw_delta, -metric_key),
        file.path(out_dir, paste0(prefix, "_comparison.csv"))
      )
      readr::write_csv(now_stats, file.path(out_dir, paste0(prefix, "_monthly_stats.csv")))

      session_dates <- sort(unique(current_data$Date[!is.na(current_data$Date)]))
      session_table <- purrr::map_dfr(session_dates, function(session_date) {
        one_session <- current_data %>% dplyr::filter(Date == session_date)
        ans <- summarize_hitting(one_session, player$hard_hit_ev[[1]])
        ans$Date <- session_date
        ans$Sessions <- 1L
        ans
      })
      if (nrow(session_table))
        session_table <- dplyr::relocate(session_table, Date)
      readr::write_csv(session_table, file.path(out_dir, paste0(prefix, "_sessions.csv")))

      message("Creating figures: ", id, " / ", side)
      panel_path <- with_stage(paste("figures", side), export_figures(
        current_data, player$player_name[[1]], REPORT_MONTH,
        side, figures_dir, prefix
      ))
      side_reports[[side]] <- list(
        data = current_data, current = now_stats, previous = prior_stats,
        comparison = comparison, prior_month = prior_month,
        prior_mismatch = mismatch_count(prior_data, prior_month),
        current_mismatch = mismatch_count(current_data, REPORT_MONTH),
        panel_path = panel_path
      )
    }

    if (!length(side_reports)) next
    combine <- COMBINE_SWITCH_HITTERS &&
      toupper(trimws(as.character(player$bats[[1]]))) == "S" &&
      all(c("Left", "Right") %in% names(side_reports))

    if (combine) {
      # ONE report, ONE Google Doc, with two dashboard + two figure pages.
      combined_dir <- file.path(OUTPUT_ROOT, slug(id), REPORT_MONTH, "combined")
      dir.create(combined_dir, recursive = TRUE, showWarnings = FALSE)
      prefix <- paste(slug(id), gsub("-", "", REPORT_MONTH), "switch", sep = "_")

      paired_panels <- with_stage("switch-hitter paired figures",
        export_switch_panels(
          side_reports[["Left"]]$data, side_reports[["Right"]]$data,
          player$player_name[[1]], REPORT_MONTH,
          file.path(combined_dir, "figures"), prefix
        )
      )
      docx_path <- file.path(combined_dir, paste0(prefix, "_report.docx"))
      message("Building combined switch-hitter report: ", id)
      L <- side_reports[["Left"]]
      with_stage("combined Word report / flextable styling",
        build_docx(
          player, "Switch", L$current, L$previous, L$comparison,
          REPORT_MONTH, L$prior_month, L$panel_path, docx_path,
          L$prior_mismatch, L$current_mismatch,
          switch_data = side_reports, paired_panels = paired_panels
        )
      )
      report_name <- sprintf("%s | %s | Switch-Hitting Report | %s",
        player$player_name[[1]], current_title, format(Sys.time(), "%Y-%m-%d %H%M"))
      doc_url <- tryCatch(
        upload_google_doc(docx_path, report_name),
        error = function(e) {
          warning("Google Docs upload failed for ", id, " (switch): ",
                  conditionMessage(e), ". Local DOCX is still available.")
          NA_character_
        }
      )
      results[[id]] <- tibble::tibble(
        player = player$player_name[[1]], side = "Switch",
        month = REPORT_MONTH,
        swings = sum(vapply(side_reports, function(x) x$current$Swings[[1]], numeric(1))),
        prior_month = paste0("L: ", L$prior_month %||% "none",
                             "; R: ", side_reports[["Right"]]$prior_month %||% "none"),
        docx = docx_path, google_doc = doc_url
      )
      message("Finished ONE combined report: ", player$player_name[[1]])
    } else {
      # For hitters with only one side, preserve the familiar 5-page document.
      for (side in names(side_reports)) {
        d <- side_reports[[side]]
        out_dir <- file.path(OUTPUT_ROOT, slug(id), REPORT_MONTH, slug(side))
        prefix <- paste(slug(id), gsub("-", "", REPORT_MONTH), slug(side), sep = "_")
        docx_path <- file.path(out_dir, paste0(prefix, "_report.docx"))
        message("Building single-side report: ", id, " / ", side)
        with_stage("Word report / flextable styling",
          build_docx(player, side, d$current, d$previous, d$comparison,
                     REPORT_MONTH, d$prior_month, d$panel_path, docx_path,
                     d$prior_mismatch, d$current_mismatch)
        )
        report_name <- sprintf("%s | %s | Hitting Report | %s | %s",
          player$player_name[[1]], current_title, side,
          format(Sys.time(), "%Y-%m-%d %H%M"))
        doc_url <- tryCatch(upload_google_doc(docx_path, report_name), error = function(e) {
          warning("Google Docs upload failed for ", id, "/", side, ": ",
                  conditionMessage(e), ". Local DOCX is still available.")
          NA_character_
        })
        results[[paste(id, side, sep = "_")]] <- tibble::tibble(
          player = player$player_name[[1]], side = side, month = REPORT_MONTH,
          swings = d$current$Swings[[1]], prior_month = d$prior_month,
          docx = docx_path, google_doc = doc_url
        )
        message("Finished: ", player$player_name[[1]], " (", side, ")")
      }
    }
  }

  if (length(results)) {
    report_index <- dplyr::bind_rows(results)
    readr::write_csv(report_index, file.path(OUTPUT_ROOT, "report_index.csv"))
    print(report_index, width = Inf)
  } else {
    warning("No report generated. Check REPORT_MONTH and sessions_manifest.csv.")
  }
}
