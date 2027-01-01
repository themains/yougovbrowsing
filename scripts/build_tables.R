# build_tables.R
# Build the tables that every paper reads, from the raw YouGov files.
#
# Usage: Rscript scripts/build_tables.R path/to/raw
# Outputs: data/release/respondents.parquet, one row per person
#          data/release/visits.parquet, one row per person and domain
#          data/restricted/respondents.parquet, with detailed party, vote and state
#          data/restricted/pages.parquet, one row per page
# Never commit or share the restricted tables.

pkgload::load_all(quiet = TRUE)

raw <- commandArgs(trailingOnly = TRUE)
stopifnot(length(raw) == 1, dir.exists(raw))

# 1. Read ---

profile <- file.path(raw, "profile.csv") |>
  readr::read_csv(show_col_types = FALSE) |>
  code_respondents() |>
  dplyr::select(
    caseid, birthyr, age_group, gender, race, educ, education, region, party,
    party_7, vote_2020,
    state_fips = inputstate
  )
# State, detailed party and vote could help identify a person.
respondents <- dplyr::select(profile, !c(party_7, vote_2020, state_fips))

pages <- file.path(raw, "realityMine_web_2022-06-01_2022-06-30.parquet") |>
  read_page_visits()

# 2. Count ---

visits <- pages |>
  dplyr::filter(!is.na(private_domain)) |>
  count_visits(caseid, private_domain)

stopifnot(
  all(pages$caseid %in% respondents$caseid),
  sum(visits$visits) == sum(!is.na(pages$private_domain))
)

# 3. Write ---

dir.create("data/release", recursive = TRUE, showWarnings = FALSE)
dir.create("data/restricted", recursive = TRUE, showWarnings = FALSE)
arrow::write_parquet(respondents, "data/release/respondents.parquet")
arrow::write_parquet(profile, "data/restricted/respondents.parquet")
arrow::write_parquet(visits, "data/release/visits.parquet")
arrow::write_parquet(pages, "data/restricted/pages.parquet")

message(sprintf(
  "%s people, %s person-domain pairs, %s pages",
  nrow(respondents), nrow(visits), nrow(pages)
))
