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
| `lessons/day1/` | Day 1 decks and scripts: executive decision challenge, data science workflow, trees and forests, writing R functions, Lending Club case |
| `lessons/day1/bramble_plus/` | Bramble+ executive decision challenge (no coding) |
| `lessons/day1/investment_sim_mtg/` | Magic: The Gathering investment simulation: functions lab and live pack opening |
| `docs/` | Pages published with GitHub Pages, including the Bramble+ dashboard |
| `lessons/day2/` | Day 2 decks and scripts: Lending Club wrap up, AI ethics and bias, adaptive mindset, OpenRouter, NLP and the GEO brand activity |
| `lessons/day2/pdca_exercise/` | Plan, Do, Check, Adjust group exercise: deck, AI Value Canvas, peer review sheet and scenario cards |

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

One package, `radarchart` (the emotion radar chart in the Airbnb NLP script), was removed from CRAN in May 2026, so `install.packages('radarchart')` fails. Install the last CRAN version from the archive instead. It is plain R code, so it works on Mac and Windows:

```r
install.packages('https://cran.r-project.org/src/contrib/Archive/radarchart/radarchart_0.3.1.tar.gz',
                 repos = NULL,
                 type  = 'source')
```

To check everything installed, run this. It lists any package that is still missing.

```r
pkgs <- c('caret', 'rpart', 'rpart.plot', 'randomForest', 'ranger', 'e1071',
          'glmnet', 'vtreat', 'MLmetrics', 'triangle', 'dplyr', 'tidyr',
          'ggplot2', 'ggthemes', 'echarts4r', 'RColorBrewer', 'tm', 'qdapRegex',
          'tidytext', 'text2vec', 'wordcloud', 'radarchart', 'httr', 'jsonlite',
          'DALEX', 'fairmodels', 'rmarkdown', 'knitr', 'flexdashboard', 'DT')
pkgs[!pkgs %in% rownames(installed.packages())]
```
