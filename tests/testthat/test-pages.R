pages <- data.frame(
  caseid = c(1, 1, 1, 2),
  private_domain = c("a.test", "a.test", "b.test", NA),
  category = c("News", "News", "", "News"),
  session_start_time = "2022-06-01 09:00:00",
  page_duration = c(10, 0, 5, 7)
)

test_that("each page is one visit, in either file format", {
  csv <- withr::local_tempfile(fileext = ".csv")
  parquet <- withr::local_tempfile(fileext = ".parquet")
  readr::write_csv(pages, csv, na = "")
  arrow::write_parquet(pages, parquet)
  for (path in c(csv, parquet)) {
    counts <- count_visits(read_page_visits(path), caseid, private_domain)
    expect_equal(counts$visits, c(2, 1, 1))
    expect_equal(counts$seconds, c(10, 5, 7))
    expect_true(is.na(counts$private_domain[3]))
    expect_equal(is.na(read_page_visits(path)$category), c(FALSE, FALSE, TRUE, FALSE))
  }
})

test_that("a session export is rejected", {
  path <- withr::local_tempfile(fileext = ".csv")
  readr::write_csv(
    data.frame(caseid = 1, private_domain = "a.test", visit_duration = 10), path
  )
  expect_error(read_page_visits(path), "not the RealityMine web export")
})

test_that("entirely blank CSV categories and domains remain missing text", {
  path <- withr::local_tempfile(fileext = ".csv")
  for (field in c("category", "private_domain")) {
    export <- pages
    export[[field]] <- ""
    readr::write_csv(export, path)
    visits <- read_page_visits(path)
    expect_identical(visits[[field]], rep(NA_character_, nrow(pages)))
  }
})
