# yougovbrowsing

Page counts and demographic codes for the June 2022 YouGov browsing panel, shared
by the papers that use it. The data are not included.

```r
library(yougovbrowsing)

pages <- read_page_visits("realityMine_web_2022-06-01_2022-06-30.parquet")
visits <- count_visits(pages, caseid, private_domain)
respondents <- code_respondents(readr::read_csv("profile.csv"))
```

A visit is one page in the RealityMine web export. The desktop and mobile exports
summarize sessions of those same pages, so `read_page_visits()` rejects them.
