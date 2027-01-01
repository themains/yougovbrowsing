race_labels <- c("White", "Black", "Hispanic", "Asian", rep("Other", 4))
education_labels <- c(
  rep("HS or Below", 2), rep("Some college or 2-year degree", 2), "College", "Postgrad"
)
vote_labels <- c("Biden", "Trump", rep("Other or did not vote", 4))
region_labels <- c("Northeast", "Midwest", "South", "West")
party_labels <- rep(c("Democrat", "Independent", "Republican"), c(3, 1, 3))
# Birth years, grouped by the age reached in 2022, the year of observation.
age_breaks <- c(1929, 1957, 1972, 1987, 1997, 2003)
age_labels <- c("65+", "50-64", "35-49", "25-34", "<25")

#' Code the YouGov profile
#'
#' Codes follow the YouGov codebook. A 2-year degree (code 4) is grouped with
#' some college.
#' Party counts leaners as partisans; "not sure" and no answer are `NA`.
#' The first level of each factor is the reference category in the papers.
#'
#' @param profile YouGov profile, one row per person.
#' @return `profile` with `gender`, `race`, `education`, `age_group`, `region`,
#'   `party`, `party_7` (1, strong Democrat, to 7, strong Republican) and
#'   `vote_2020`.
#' @export
code_respondents <- function(profile) {
  if (anyDuplicated(profile$caseid)) rlang::abort("`profile` repeats a caseid.")
  profile |>
    dplyr::mutate(
      gender = label_codes(.data$gender, c("Male", "Female")),
      race = label_codes(.data$race, race_labels),
      education = label_codes(.data$educ, education_labels),
      region = label_codes(.data$region, region_labels, missing = -1),
      party = label_codes(.data$pid7, party_labels, missing = c(-1, 8, 9)),
      party_7 = dplyr::if_else(.data$pid7 %in% 1:7, .data$pid7, NA),
      vote_2020 = label_codes(.data$presvote20post, vote_labels, missing = -1),
      age_group = cut(.data$birthyr, age_breaks, age_labels) |>
        factor(levels = rev(age_labels))
    )
}

# Codes index into labels. A code outside the codebook stops the run.
label_codes <- function(codes, labels, missing = NULL) {
  codes[codes %in% missing] <- NA
  unknown <- setdiff(codes, c(seq_along(labels), NA))
  if (length(unknown) > 0) {
    rlang::abort(paste("Unknown code:", paste(unknown, collapse = ", ")))
  }
  factor(labels[codes], levels = unique(labels))
}
