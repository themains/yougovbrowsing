page_columns <- c(
  caseid = "caseid",
  private_domain = "private_domain",
  category = "category",
  started_at_local = "session_start_time",
  seconds = "page_duration"
)

#' Read page visits from the RealityMine web export
#'
#' Each row of the web export is one page. The separate desktop and mobile
#' exports are rejected: their rows summarize sessions whose pages the web
#' export already lists, so adding them counts the same browsing twice.
#'
#' @param path Web export, as CSV (optionally compressed) or Parquet.
#' @return A tibble with one row per page: `caseid`, `private_domain`,
#'   `category`, `started_at_local` and `seconds`. A blank domain or
#'   category is `NA`.
#' @export
read_page_visits <- function(path) {
  is_parquet <- grepl("[.]parquet$", path)
  available <- if (is_parquet) {
    names(arrow::open_dataset(path))
  } else {
    names(readr::read_csv(path, n_max = 0, show_col_types = FALSE))
  }
  absent <- setdiff(page_columns, available)
  if (length(absent) > 0) {
    rlang::abort(c(
      "This file is not the RealityMine web export.",
      x = paste("Missing columns:", paste(absent, collapse = ", "))
    ))
  }
  pages <- if (is_parquet) {
    arrow::read_parquet(path, col_select = dplyr::all_of(unname(page_columns)))
  } else {
    readr::read_csv(
      path,
      col_select = dplyr::all_of(unname(page_columns)),
      col_types = readr::cols(
        private_domain = readr::col_character(),
        category = readr::col_character()
      ),
      show_col_types = FALSE
    )
  }
  pages |>
    dplyr::rename(dplyr::all_of(page_columns)) |>
    dplyr::mutate(dplyr::across(
      c("private_domain", "category"), \(x) dplyr::na_if(x, "")
    ))
}

#' Count pages and seconds
#'
#' @param pages Output of [read_page_visits()].
#' @param ... Columns to count by, such as `caseid, private_domain`.
#' @return A tibble with one row per group, and `visits` and `seconds`.
#' @export
count_visits <- function(pages, ...) {
  pages |>
    dplyr::group_by(...) |>
    dplyr::summarize(
      visits = dplyr::n(),
      seconds = sum(.data$seconds),
      .groups = "drop"
    )
}
