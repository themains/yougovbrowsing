profile <- data.frame(
  caseid = 1:4, gender = c(1, 2, 1, 2), race = c(1, 4, 5, 8), educ = c(1, 4, 5, 6),
  region = c(1:3, -1), pid7 = c(3, 4, 5, 8), birthyr = c(1957, 1958, 1997, 1998),
  presvote20post = c(1, 2, 6, -1)
)

test_that("codes follow the codebook", {
  coded <- code_respondents(profile)
  expect_equal(as.character(coded$race), c("White", "Asian", "Other", "Other"))
  expect_equal(
    as.character(coded$education),
    c("HS or Below", "Some college or 2-year degree", "College", "Postgrad")
  )
  expect_equal(
    as.character(coded$party), c("Democrat", "Independent", "Republican", NA)
  )
  expect_equal(coded$party_7, c(3, 4, 5, NA))
  expect_equal(as.character(coded$vote_2020), c("Biden", "Trump", "Other or did not vote", NA))
  expect_equal(as.character(coded$region), c("Northeast", "Midwest", "South", NA))
  expect_equal(as.character(coded$age_group), c("65+", "50-64", "25-34", "<25"))
})

test_that("unknown codes and repeated people stop the run", {
  expect_error(code_respondents(transform(profile, educ = 7)), "Unknown code")
  expect_error(code_respondents(transform(profile, caseid = 1)), "repeats")
})
