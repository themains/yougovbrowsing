# yougovbrowsing

Page counts and demographic codes for the June 2022 YouGov browsing panel, shared
by the papers that use it. The data are not included.

Build the tables once, from the raw YouGov files:

```sh
Rscript scripts/build_tables.R path/to/raw
```

| Table | One row per |
|---|---|
| `data/release/respondents.parquet` | person, with coded demographics |
| `data/release/visits.parquet` | person and domain, with visits and seconds |
| `data/restricted/respondents.parquet` | person, adding 7-point party, 2020 vote and state |
| `data/restricted/pages.parquet` | page |

A visit is one page in the RealityMine web export. The desktop and mobile exports
summarize sessions of those same pages, so `read_page_visits()` rejects them.
Ages are as of 2022. Codes follow the YouGov codebook.

The tables describe individuals, so git ignores `data/`. The released respondent
table leaves out state, detailed party and vote.
