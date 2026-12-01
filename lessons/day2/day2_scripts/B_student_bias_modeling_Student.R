#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: Build an admissions model and test it for bias
#' Data: teaching-datasets syntheticBias_admission.csv; original https://raw.githubusercontent.com/Opensourcefordatascience/Data-sets/refs/heads/master/admission.csv with a synthetic gender column

# Options
options(scipen = 999)

# Libraries
library(ggplot2)
library(ggthemes)
library(randomForest)
library(MLmetrics)

# Custom function: share of each group predicted to be admitted, relative to the base group
demParity <- function(preds, group, positive = '1', base = 'Male'){
  admitDF   <- data.frame(admitRate = preds == positive, group = group)
  parityDF  <- aggregate(admitRate ~ group, data = admitDF, FUN = mean) # share of each group predicted admitted (T = 1, F = 0)
  parityDF$parity    <- parityDF$admitRate / parityDF$admitRate[parityDF$group == base]
  parityDF$admitRate <- round(parityDF$admitRate, 3)
  parityDF$parity    <- round(parityDF$parity, 2)
  return(parityDF)
}

# Data
admissions <- read.csv('https://raw.githubusercontent.com/kwartler/teaching-datasets/refs/heads/main/syntheticBias_admission.csv')

# Sample: 80/20 split with set.seed(1234); name them train and validation



# Explore: head(), summary(), a table of admissionStatus by syntheticGender and 2 ggplots



# Modify: make admissionStatus and syntheticGender factors in both partitions



# Model: a random forest called admitFit; should gender be an input?



# Assess: predictions with type = 'response' and Accuracy() for train and validation



# Append the predictions to train and validation as a column called preds



# Demographic parity with demParity(); below 0.8 fails the four-fifths rule of thumb



# Refit without syntheticGender; what happens to accuracy and parity?



# End
