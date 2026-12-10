#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: Build a resume screening model, test it for bias and find proxy variables
#' Data: teaching-datasets HR Hiring (Bias & Fairness).csv

# Options
options(scipen = 999)

# Libraries
library(text2vec)
library(caret)
library(tm)
library(glmnet)
library(MLmetrics)
library(vtreat)
library(DALEX)
library(fairmodels) # replaces the archived fairness package

# Custom function: clean resume text
resumeClean <- function(xVec, stops = stopwords('SMART')){
  xVec <- removePunctuation(xVec)
  xVec <- stripWhitespace(xVec)
  xVec <- tolower(xVec)
  xVec <- removeWords(xVec, stops)
  return(xVec)
}

# Data
candidates <- read.csv('https://github.com/kwartler/teaching-datasets/raw/refs/heads/main/HR%20Hiring%20(Bias%20&%20Fairness).csv')

# Sample
set.seed(1234)
idx             <- createDataPartition(candidates$Hired, p = .7, list = F)
trainCandidates <- candidates[idx, ]
testCandidates  <- candidates[-idx, ]

# Explore
head(trainCandidates, 2)
table(trainCandidates$Hired)
table(trainCandidates$Gender, trainCandidates$Hired)

# Modify: clean the text and make a document term matrix
trainCandidates$Summary <- resumeClean(as.character(trainCandidates$Summary))
iterMaker       <- itoken(trainCandidates$Summary)
textVocab       <- create_vocabulary(iterMaker, ngram = c(1, 3))
prunedTextVocab <- prune_vocabulary(textVocab,
                                    term_count_min     = 10,
                                    doc_proportion_max = 0.5,
                                    doc_proportion_min = 0.001)
vectorizer  <- vocab_vectorizer(prunedTextVocab)
trainingDTM <- create_dtm(iterMaker, vectorizer)
dim(trainingDTM)

# Append the DTM and drop the ID, the raw text and the protected variables
allCandidateData <- cbind(trainCandidates, as.matrix(trainingDTM))
drops            <- c('ApplicationID', 'AgeBracket', 'Gender', 'Summary')
modelingData     <- allCandidateData[, !(names(allCandidateData) %in% drops)]

# Variable treatment plan
plan          <- designTreatmentsC(modelingData,
                                   names(modelingData),
                                   'Hired',
                                   'Yes')
preparedTrain <- prepare(plan, modelingData)
preparedTrain <- preparedTrain[, -grep('Hired|_catP', names(preparedTrain))]

# Model
candidateFit <- cv.glmnet(as.matrix(preparedTrain),
                          y            = as.factor(trainCandidates$Hired),
                          alpha        = 0.9,
                          family       = 'binomial',
                          type.measure = 'auc',
                          nfolds       = 3,
                          intercept    = F)

# Assess
trainPreds <- predict(candidateFit,
                      as.matrix(preparedTrain),
                      type = 'class',
                      s    = 'lambda.min')
table(trainPreds, trainCandidates$Hired)
Accuracy(trainPreds, trainCandidates$Hired)

# DALEX stands for moDel Agnostic Language for Exploration and eXplanation
# An explainer object wraps any model (glmnet, random forest, etc.) with its data, actuals and predict function
# so fairness and explanation tools can treat every model the same way
explainer <- explain(candidateFit,
                     data             = as.matrix(preparedTrain),
                     y                = ifelse(trainCandidates$Hired == 'Yes', 1, 0),
                     label            = 'Lasso Model',
                     type             = 'classification',
                     predict_function = function(m, x) as.numeric(predict(m, x, type = 'response', s = 'lambda.min')))

# Fairness check by gender, which was never in the model
fairnessObj <- fairness_check(explainer,
                              protected  = as.factor(trainCandidates$Gender),
                              privileged = 'Male')

# Statistical parity ratio: 1.0 is equal treatment; 0.5 means women are predicted
# hired at half the rate of men; below 0.8 fails the four-fifths rule of thumb
print(fairnessObj)
plot(fairnessObj)

# Gender was dropped, so why is there bias? Predict gender from the same inputs
genderFit <- cv.glmnet(as.matrix(preparedTrain),
                       y         = as.factor(trainCandidates$Gender),
                       alpha     = 0.9,
                       family    = 'binomial',
                       nfolds    = 3,
                       intercept = F)

# Terms that predict "Male" are proxies for gender
genderTerms <- as.matrix(coef(genderFit, s = 'lambda.min'))
genderTerms <- data.frame(term = rownames(genderTerms), value = genderTerms[, 1], row.names = NULL)
genderTerms <- subset(genderTerms, genderTerms$value != 0 & genderTerms$term != '(Intercept)')
genderTerms <- genderTerms[order(genderTerms$value, decreasing = T), ]
head(genderTerms, 15)

# Repeat for age
# R puts factor levels in alphabetical order, i.e. "40 and Over" before "Under 40"
# Therefore the GLM predicts the 2nd level, so positive terms would point to "Under 40"
# Setting the levels puts "40 and Over" 2nd, so the top terms are proxies for older applicants
ageFit <- cv.glmnet(as.matrix(preparedTrain),
                    y         = factor(trainCandidates$AgeBracket, levels = c('Under 40', '40 and Over')),
                    alpha     = 0.9,
                    family    = 'binomial',
                    nfolds    = 3,
                    intercept = F)

# Terms that predict "40 and Over"
ageTerms <- as.matrix(coef(ageFit, s = 'lambda.min'))
ageTerms <- data.frame(term = rownames(ageTerms), value = ageTerms[, 1], row.names = NULL)
ageTerms <- subset(ageTerms, ageTerms$value != 0 & ageTerms$term != '(Intercept)')
ageTerms <- ageTerms[order(ageTerms$value, decreasing = T), ]
head(ageTerms, 15)

# End
