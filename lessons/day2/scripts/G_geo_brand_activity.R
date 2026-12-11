#' Ted Kwartler
#' Dec 12, 2026
#' Purpose: GEO (generative engine optimization) brand activity. When people
#'          ask an AI assistant for a recommendation, which brands come up?
#'          You pick a brand, ask 5 models 10 questions twice (100 calls),
#'          then measure your brand's visibility with keyword scanning, bag of
#'          words, and a second LLM acting as an analyst.

# library & options
library(httr)
library(jsonlite)
library(tm)
library(qdapRegex)
library(ggplot2)
library(ggthemes)
library(wordcloud)
library(RColorBrewer)
options(stringsAsFactors = FALSE)

### 0. YOUR KEY & CUSTOM FUNCTIONS
# Keys live in your .Renviron file, never in a script. See keys.example.md
nchar(Sys.getenv('OPENROUTER_API_KEY')) > 0 # TRUE means R found your key

# The same askLLM() from E_openrouter_basics.R
askLLM <- function(prompt,
                   model       = 'openai/gpt-4o-mini',
                   system      = NULL,
                   temperature = 0.7,
                   maxTokens   = 2000,
                   key         = Sys.getenv('OPENROUTER_API_KEY')) {
  if (is.null(system)) {
    msgs <- list(list(role = 'user', content = prompt))
  } else {
    msgs <- list(list(role = 'system', content = system),
                 list(role = 'user',   content = prompt))
  }
  # reasoning: newer models "think" before answering; low effort keeps answers fast,
  # and exclude = T returns only the answer, not the thinking, so it stays out of the text analysis
  body <- list(model       = model,
               messages    = msgs,
               temperature = temperature,
               max_tokens  = maxTokens,
               reasoning   = list(effort = 'low', exclude = T))
  # RETRY() is httr's POST() with up to 3 tries, pausing longer each time.
  # It retries busy or failed servers (rate limits, 500s) but stops at once on errors
  # a retry cannot fix: bad request, bad key, no credits, wrong model id
  resp <- RETRY('POST', 'https://openrouter.ai/api/v1/chat/completions',
                add_headers(Authorization  = paste('Bearer', key),
                            `Content-Type` = 'application/json'),
                body         = toJSON(body, auto_unbox = TRUE),
                times        = 3,
                terminate_on = c(400, 401, 402, 403, 404))
  # httr::content() not content(): library(tm) loads the NLP package, which has its own
  # content() function and masks httr's. The :: tells R exactly which package to use
  if (status_code(resp) == 200) {
    answer <- httr::content(resp)$choices[[1]]$message$content
  } else {
    warning(paste('Status', status_code(resp), 'from', model, ':',
                  httr::content(resp)$error$message))
    answer <- NA
  }
  # A model can spend its whole token budget thinking and return no text
  emptyAnswer <- is.null(answer) || length(answer) == 0 || nchar(answer) == 0
  if (emptyAnswer) {
    return(NA)
  } else {
    return(answer)
  }
}

# Lower case that returns NA instead of stopping on a strange character
tryTolower <- function(x){
  tryError <- tryCatch(tolower(x), error = function(e) e)
  if (!inherits(tryError, 'error')){
    y <- tolower(x)
  } else {
    y <- NA
  }
  return(y)
}

# Same cleaning steps as the Airbnb script
cleanCorpus <- function(corpus, customStopwords){
  corpus <- tm_map(corpus, content_transformer(qdapRegex::rm_url))
  corpus <- tm_map(corpus, content_transformer(tryTolower))
  corpus <- tm_map(corpus, removeWords, customStopwords)
  corpus <- tm_map(corpus, removePunctuation, ucp = TRUE)
  corpus <- tm_map(corpus, removeNumbers)
  corpus <- tm_map(corpus, stripWhitespace)
  return(corpus)
}

# Which brand is named first in a response? NA when none are named
firstBrand <- function(answer, brands){
  pos <- rep(NA, length(brands))
  for (i in 1:length(brands)) {
    hit <- regexpr(brands[i], answer, ignore.case = TRUE)
    if (hit > 0) {
      pos[i] <- hit
    } else {
      pos[i] <- NA
    }
  }
  if (all(is.na(pos))) {
    winner <- NA
  } else {
    winner <- brands[which.min(pos)]
  }
  return(winner)
}

# Builds the analyst prompt: one answer, one brand, and the JSON keys to return
judgePrompt <- function(answer, brand){
  p <- paste0('Brand: ', brand, '\n',
              'Text to analyze:\n"""', answer, '"""\n',
              'Return JSON with these keys:\n',
              'mentioned: true or false, is the brand named in the text\n',
              'rank: the position of the brand among all brands named (1 = first), or null\n',
              'sentiment: "positive", "neutral", "negative" or "not mentioned" toward the brand\n',
              'attributes: up to 3 short phrases the text associates with the brand, or an empty list')
  return(p)
}

### 1. YOUR BRAND: change these three lines
myBrand     <- 'Hoka'
myCategory  <- 'running shoes'
competitors <- c('Nike', 'Adidas', 'Brooks', 'Asics', 'New Balance', 'Saucony')
# Tip: avoid brand names that are everyday words (ie "On", "Gap"); every
# "on" in a response would count as a mention

allBrands <- c(myBrand, competitors)

### 2. THE QUESTIONS & MODELS: 10 questions x 5 models x 2 repeats = 100 calls
# Unbranded questions are the GEO test: does the AI bring your brand up
# on its own? Branded questions show how the AI describes your brand.
questions <- data.frame(
  type   = c(rep('unbranded', 8), rep('branded', 2)),
  prompt = c(paste('What are the best', myCategory, 'brands right now?'),
             paste('I am a beginner. Which', myCategory, 'should I buy?'),
             paste('Which', myCategory, 'brand gives the best value for money?'),
             paste('Which', myCategory, 'brands are the most comfortable?'),
             paste('Which', myCategory, 'brands are the most sustainable?'),
             paste('Recommend a premium', myCategory, 'brand and explain why.'),
             paste('What', myCategory, 'brands do experts recommend?'),
             paste('Which', myCategory, 'brands should I avoid and why?'),
             paste('What is', myBrand, 'known for?'),
             paste0('What are the downsides of ', myBrand, '?')))
questions$questionID <- paste0('Q', 1:nrow(questions))
questions

# Five models from different companies
# https://openrouter.ai/models
modelList <- c('openai/gpt-5.4',
               'google/gemini-4-hydrogen',
               'anthropic/claude-sonnet-5.5',
               'deepseek/deepseek-v4.1-flash',
               'qwen/qwen4-35b-a3b')

# Check that the models are still offered
liveModels <- httr::content(GET('https://openrouter.ai/api/v1/models'))
liveModels <- sapply(liveModels$data, function(x) x$id)
modelList %in% liveModels

# Every combination of question, model and repeat: one row per call
calls <- expand.grid(questionID = questions$questionID,
                     model      = modelList,
                     repeatNum  = 1:2,
                     stringsAsFactors = FALSE)
calls <- merge(calls, questions, by = 'questionID')
calls$answer <- NA
nrow(calls) # 100

### 3. COLLECT: 100 calls in a brand name folder
geoDir <- paste0('personalFiles/GEO_responses_', make.names(myBrand))
dir.create(geoDir, recursive = T, showWarnings = F)
savePth <- file.path(geoDir, paste0(make.names(myBrand), '_geo_responses_'))

# Loop through the LLM calls, saving each answer as its own CSV
allResponseList <- list()
for (i in 1:nrow(calls)) {
  print(paste(i, 'of', nrow(calls),
              'model', calls$model[i], 'question', calls$questionID[i]))
  x  <- askLLM(calls$prompt[i], model = calls$model[i])
  df <- calls[i, ]
  df$answer <- x
  if (is.na(x)) {
    print('No answer came back; this row is dropped below')
  } else {
    write.csv(df, paste0(savePth, i, '.csv'), row.names = F)
  }
  allResponseList[[i]] <- df
}

# Stack the 100 rows back into one data frame
allResponseDF <- do.call(rbind, allResponseList)

# ID and drop NA responses
sum(is.na(allResponseDF$answer))
allResponseDF <- allResponseDF[!is.na(allResponseDF$answer), ]

# Read a few answers before measuring anything
cat(allResponseDF$answer[1])
cat(allResponseDF$answer[sample(1:nrow(allResponseDF), 1)])

### 4. KEYWORD SCANNING: share of answers that mention each brand when not prompted
unbranded <- allResponseDF[allResponseDF$type == 'unbranded', ]
nrow(unbranded)

visibility <- data.frame(brand = allBrands, mentionRate = NA)
for (i in 1:length(allBrands)) {
  hits <- grepl(allBrands[i], unbranded$answer, ignore.case = TRUE)
  visibility$mentionRate[i] <- round(mean(hits) * 100, 1)
}
visibility <- visibility[order(visibility$mentionRate, decreasing = TRUE), ]
visibility

visibility$isMine <- visibility$brand == myBrand
ggplot(visibility, aes(x = mentionRate, 
                       y = reorder(brand, mentionRate), 
                       fill = isMine)) +
  geom_col() +
  scale_fill_manual(values = c('grey60', 'darkred'), guide = 'none') +
  theme_gdocs() +
  labs(x = '% of unbranded answers that mention the brand', y = '',
       title = 'AI visibility: who gets recommended?')

# Anchor brand's mention rate by model, do some models show preference?
unbranded$mine <- grepl(myBrand, unbranded$answer, ignore.case = TRUE)
byModel        <- aggregate(mine ~ model, data = unbranded, mean)
byModel$mine   <- round(byModel$mine * 100, 1)
byModel[order(byModel$mine, decreasing = TRUE), ]

# Now by question: which shopping situations include the anchor brand?
byQuestion <- aggregate(mine ~ prompt, data = unbranded, mean)
byQuestion$mine <- round(byQuestion$mine * 100, 1)
byQuestion[order(byQuestion$mine, decreasing = TRUE), ]

# Being named first matters; people read the top of the answer
unbranded$firstNamed <- NA
for (i in 1:nrow(unbranded)) {
  unbranded$firstNamed[i] <- firstBrand(unbranded$answer[i], allBrands)
}
sort(table(unbranded$firstNamed, useNA = 'ifany'), decreasing = TRUE)

# Same question, same model, asked twice: did the answer change?
repeatCheck <- aggregate(mine ~ questionID + model, data = unbranded, sum)
repeatCheck

# Tally how often anchor brand is mentioned by model by question out of 2 changes.
table(repeatCheck$mine) 

### 5. BAG OF WORDS: top words and a word cloud
# Every answer that mentions your brand, branded and unbranded questions
mineTxt <- allResponseDF[grepl(myBrand, allResponseDF$answer, ignore.case = TRUE), ]
nrow(mineTxt)

# LLM answers use markdown (**bold**, ### headers); strip the symbols
mineTxt$answer <- gsub('[*#_`>|-]', ' ', mineTxt$answer)
mineTxt$answer <- gsub('[‘’]', "'", mineTxt$answer)

# Stop words: common words, your brand name (every answer here mentions it,
# so it would dominate the cloud), the category words and words every
# answer uses. Competitor names stay in.
customStopwords <- c(stopwords('english'),
                     strsplit(tolower(myBrand), ' ')[[1]],
                     strsplit(tolower(myCategory), ' ')[[1]],
                     'brand', 'brands', 'also', 'known', 'can', 'may', 'well',
                     'many', 'often', 'however', 'overall', 'options', 'choice')

mineCorpus <- VCorpus(VectorSource(mineTxt$answer))
mineCorpus <- cleanCorpus(mineCorpus, customStopwords)
mineDTM    <- DocumentTermMatrix(mineCorpus)
mineDTMm   <- as.matrix(mineDTM)

# Term frequency
termFreq <- colSums(mineDTMm)
termFreq <- data.frame(word = names(termFreq), frequency = termFreq, row.names = NULL)
termFreq <- termFreq[order(termFreq$frequency, decreasing = TRUE), ]
head(termFreq, 20)

ggplot(termFreq[1:15, ], aes(x = frequency, y = reorder(word, frequency))) +
  geom_col(fill = 'darkred') +
  theme_gdocs() +
  labs(x = 'Frequency', y = '', title = paste('Top words in answers mentioning', myBrand))

# Word cloud
wordcloud(termFreq$word,
          termFreq$frequency,
          max.words    = 75,
          random.order = FALSE,
          colors       = brewer.pal(8, 'Reds')[4:8])

### 6. LLM as a JUDGE: read every answer and score it
# Keyword scanning cannot tell praise from criticism. Ask a model to read
# each answer and return structured JSON we can count.
judgeSystem <- 'You are a careful brand analyst. Reply with JSON only, no other text.'
# The analyst reads every answer; each judgment is saved as its own CSV
judgePth <- file.path(geoDir, paste0(make.names(myBrand), '_geo_judged_'))
allJudgedList <- list()
for (i in 1:nrow(allResponseDF)) {
  print(paste('Judging', i, 'of', nrow(allResponseDF)))
  raw <- askLLM(judgePrompt(allResponseDF$answer[i], myBrand),
                model = 'openai/gpt-4o-mini', system = judgeSystem,
                temperature = 0, maxTokens = 2000)
  raw    <- gsub('```json|```', '', raw) # some models wrap JSON in code fences
  parsed <- tryCatch(fromJSON(raw), error = function(e) NULL)
  df <- allResponseDF[i, c('questionID', 'type', 'model', 'repeatNum', 'answer')]
  if (!is.null(parsed) && !is.null(parsed$sentiment)) {
    df$mentioned  <- isTRUE(parsed$mentioned)
    df$rank       <- ifelse(is.null(parsed$rank), NA, parsed$rank)
    df$sentiment  <- parsed$sentiment
    df$attributes <- paste(unlist(parsed$attributes), collapse = '; ')
    write.csv(df, paste0(judgePth, i, '.csv'), row.names = F)
  } else {
    df$mentioned  <- NA
    df$rank       <- NA
    df$sentiment  <- NA
    df$attributes <- NA
    print('Could not read the JSON; this row is dropped below')
  }
  allJudgedList[[i]] <- df
}

# Stack the judgments into one data frame, then drop rows the analyst could not read
allJudgedDF <- do.call(rbind, allJudgedList)
sum(is.na(allJudgedDF$sentiment))
allJudgedDF <- allJudgedDF[!is.na(allJudgedDF$sentiment), ]

# Sentiment toward your brand, by question type
table(allJudgedDF$type, allJudgedDF$sentiment)

# Average rank when mentioned on unbranded questions (1 = named first)
judgedUnbranded <- allJudgedDF[allJudgedDF$type == 'unbranded' &
                                 allJudgedDF$mentioned %in% T, ]
mean(judgedUnbranded$rank, na.rm = T)
aggregate(rank ~ model, data = judgedUnbranded, mean)

# What the models associate with your brand
brandTerms <- unlist(strsplit(tolower(allJudgedDF$attributes), '; '))
brandTerms <- brandTerms[!is.na(brandTerms) & brandTerms != '']
head(sort(table(brandTerms), decreasing = T), 15)

# Check the analyst: does it agree with keyword scanning?
allJudgedDF$keywordHit <- grepl(myBrand, allJudgedDF$answer, ignore.case = T)
table(keyword = allJudgedDF$keywordHit, llm = allJudgedDF$mentioned)

# Read the disagreements. Who was wrong, the regex or the LLM?
disagree <- which(allJudgedDF$keywordHit != allJudgedDF$mentioned)
if (length(disagree) > 0) {
  cat(allJudgedDF$answer[disagree[1]])
} else {
  print('No disagreements')
}

### 7. LET AN LLM DRAFT THE BRIEF, THEN CHECK IT AGAINST YOUR NUMBERS
myRate <- visibility$mentionRate[visibility$brand == myBrand]
facts <- paste0(
  'Brand: ', myBrand, ' (', myCategory, ')\n',
  'Mention rate on unbranded questions by brand (%): \n',
  paste(visibility$brand, visibility$mentionRate, sep = ' ', collapse = ', '), '\n',
  myBrand, ' mention rate by model (%): \n',
  paste(byModel$model, byModel$mine, sep = ' ', collapse = ', '), '\n',
  'Sentiment counts toward ', myBrand, ': ',
  paste(names(table(allJudgedDF$sentiment)), table(allJudgedDF$sentiment), collapse = ', '), '\n',
  'Top associated words: \n', paste(head(termFreq$word, 15), collapse = ', '), '\n',
  'Top attributes from the analyst model: \n',
  paste(names(head(sort(table(brandTerms), decreasing = T), 8)), collapse = ', '), '\n')
cat(facts)

brief <- askLLM(paste0('Using only these facts, write a 150 word brief for the ',
                       myBrand, ' chief marketing officer on how AI assistants ',
                       'portray the brand and two actions to improve its visibility.\n\n',
                       facts),
                model = 'anthropic/claude-haiku-5.5', maxTokens = 2000)
cat(brief)
# Before you use it: does every number in the brief match the facts above?

### 8. YOUR SUBMISSION: answer in a few sentences each
# 1. On unbranded questions, how visible is your brand compared to competitors?
# 2. Which model and which shopping situation include your brand least often?
# 3. How do the models describe your brand (bag of words and analyst attributes)?
# 4. Where did keyword scanning and the analyst LLM disagree, and who was right?
# 5. Did the LLM brief state anything your numbers do not support?
# 6. One recommendation for the brand, and what data you would want next.

# End
