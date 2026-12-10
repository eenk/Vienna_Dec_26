# Data Analytics in R

Executive MBA, Digital Transformation & Data Science | WU Executive Academy, Vienna
December 11 and 12, 2026 | Instructor: Ted Kwartler

The syllabus is in [`syllabus/`](syllabus/).

## Repository layout

| Folder | What is in it |
|--------|---------------|
| `syllabus/` | Course syllabus |
| `personalFiles/` | Your working folder: save copies of scripts and your assignments here; git ignores its contents |
| `winter_module_assignments/PreModuleAssignment/` | Pre-module assignment for each track (basic, advanced, master), due December 11 |
| `winter_module_assignments/PostModuleAssignment/` | Post-module used car assignment data for each track, due January 11 |
| `lessons/day1/` | Day 1 decks, numbered in teaching order: welcome (AA), workflow and preprocessing (A), decision trees (B), random forests (C), writing R functions (E), the Magic: The Gathering investment simulation (F) and consumer credit (G) |
| `lessons/day1/data/` | Day 1 data: the Magic: The Gathering price lists, pack odds and pack opening sheets |
| `lessons/day1/scripts/` | Day 1 R scripts, lettered to match the decks |
| `lessons/day1/bramble_plus/` | Bramble+ executive decision challenge (no coding): scenario brief, role memos and the dashboard source |
| `lessons/day2/` | Day 2 decks: visualization (AA), AI ethics (A), AI bias (B), adaptive mindset (C), OpenRouter (E), NLP and GEO (F), RAG and agents (H) |
| `lessons/day2/data/` | Day 2 Wi-Fi backups: Airbnb reviews and the NRC lexicon |
| `lessons/day2/scripts/` | Day 2 R scripts, lettered to match the decks |
| `lessons/day2/ethics_articles/` | Readings for the AI ethics session, with optional extras |
| `lessons/day2/pdca_exercise/` | Plan, Do, Check, Adjust group exercise: deck, AI Value Canvas, peer review sheet and scenario cards |
| `docs/` | Pages published with GitHub Pages: the Bramble+ dashboard and the Agentic SWOT page |

## Before Day 1

1. Install R and RStudio: [posit.co/download/rstudio-desktop](https://posit.co/download/rstudio-desktop/)
2. Install Git: [git-scm.com/downloads](https://git-scm.com/downloads)
3. Clone this repository and open `Vienna_Dec_26.Rproj` in RStudio.
4. Install the packages in [Packages](#packages) below. We also do this together in the first few minutes of class, so do not worry if one fails.
5. Complete the [pre-module assignment](winter_module_assignments/PreModuleAssignment/) for your track, due Friday, December 11, 9am CET via Moodle.
6. Optional: create an [OpenRouter](https://openrouter.ai) account and fund a small credit. A class key will also be provided. See [`keys.example.md`](keys.example.md) for where to store a key; never commit keys to a repository.


## Packages

Copy this into the RStudio console and run it once. It takes a few minutes.

```r
install.packages(c(
  # Modeling and data prep (Day 1 and the bias lab)
  'caret', 'rpart', 'rpart.plot', 'randomForest', 'ranger', 'e1071',
  'glmnet', 'vtreat', 'MLmetrics', 'triangle',
  # Data handling and charts
  'dplyr', 'tidyr', 'ggplot2', 'ggthemes', 'echarts4r', 'RColorBrewer',
  # Text mining (Day 2)
  'tm', 'qdapRegex', 'tidytext', 'text2vec', 'wordcloud',
  # Calling large language models through OpenRouter
  'httr', 'jsonlite',
  # Fairness checks in the bias lab
  'DALEX', 'fairmodels',
  # R Markdown (advanced pre-assignment and the master track dashboard)
  'rmarkdown', 'knitr', 'flexdashboard', 'DT'
))
```

To check everything installed, run this. It lists any package that is still missing.

```r
pkgs <- c('caret', 'rpart', 'rpart.plot', 'randomForest', 'ranger', 'e1071',
          'glmnet', 'vtreat', 'MLmetrics', 'triangle', 'dplyr', 'tidyr',
          'ggplot2', 'ggthemes', 'echarts4r', 'RColorBrewer', 'tm', 'qdapRegex',
          'tidytext', 'text2vec', 'wordcloud', 'httr', 'jsonlite',
          'DALEX', 'fairmodels', 'rmarkdown', 'knitr', 'flexdashboard', 'DT')
pkgs[!pkgs %in% rownames(installed.packages())]
```
