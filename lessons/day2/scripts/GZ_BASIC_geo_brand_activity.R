#' Ted Kwartler
#' Dec 12, 2026
#' Purpose: BASIC GEO activity. Ask an AI the same shopping question 100 times,
#'          use a second AI to pull out what it says about each brand,
#'          then compare the brands' words with a bar chart and a word cloud.

# library & options
library(httr)
library(jsonlite)
library(tm)
library(ggplot2)
library(wordcloud)
options(stringsAsFactors = FALSE)

### 1. YOUR CHOICES: change these lines
# The model that answers the question. Paste in any slug from https://openrouter.ai/models
answerModel <- 'openai/gpt-5.4'
#answerModel <- 'anthropic/claude-sonnet-5.5'
#answerModel <- 'google/gemini-4-hydrogen'

# The model that reads the answers and finds the brands
judgeModel <- 'anthropic/claude-haiku-5.5'

# Your question; write your own inside the quotes
q1 <- 'What brand of shoes should I wear?'

# How many times to ask it
nCalls <- 100

### 2. THE askLLM FUNCTION: sends one prompt to OpenRouter, returns the answer
# Your key lives in your .Renviron file, never in a script
nchar(Sys.getenv('OPENROUTER_API_KEY')) > 0 # TRUE means R found your key

askLLM <- function(prompt,
                   model       = 'openai/gpt-5.4',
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
  body <- list(model       = model,
               messages    = msgs,
               temperature = temperature,
               max_tokens  = maxTokens,
               reasoning   = list(effort = 'low', exclude = T))
  # RETRY tries up to 3 times if the server is busy
  resp <- RETRY('POST', 'https://openrouter.ai/api/v1/chat/completions',
                add_headers(Authorization  = paste('Bearer', key),
                            `Content-Type` = 'application/json'),
                body         = toJSON(body, auto_unbox = TRUE),
                times        = 3,
                terminate_on = c(400, 401, 402, 403, 404))
  # httr::content tells R to use httr's version, not tm's
  if (status_code(resp) == 200) {
    answer <- httr::content(resp)$choices[[1]]$message$content
  } else {
    warning(paste('Status', status_code(resp), 'from', model))
    answer <- NA
  }
  if (is.null(answer) || length(answer) == 0 || nchar(answer) == 0) {
    return(NA)
  } else {
    return(answer)
  }
}

### 3. ASK THE QUESTION 100 TIMES
# The same question, repeated
allQuestions <- rep(q1, nCalls)

# The system prompt tells the AI how to behave: name and compare brands
answerSystem <- 'You are a shopping assistant. Recommend specific brands by name and compare at least three of them.'

# A new folder named with today's date and time, so nothing is ever overwritten
saveDir <- paste0('personalFiles/BASIC_geo_', make.names(Sys.time()))
dir.create(saveDir, recursive = T, showWarnings = F)

allResponseList <- list()
for (i in 1:length(allQuestions)) {
  print(paste('Asking', i, 'of', length(allQuestions)))
  answer <- askLLM(allQuestions[i], model = answerModel, system = answerSystem)
  df <- data.frame(callID = i, question = allQuestions[i], answer = answer)
  write.csv(df, file.path(saveDir, paste0('response_', i, '.csv')), row.names = F)
  allResponseList[[i]] <- df
}

# Stack the 100 answers into one table, and drop any that came back empty
allResponseDF <- do.call(rbind, allResponseList)
allResponseDF <- allResponseDF[!is.na(allResponseDF$answer), ]
nrow(allResponseDF)

# Read one answer
cat(allResponseDF$answer[1])

### 4. LLM AS A JUDGE: which brands, and what was said about each?
judgeSystem <- 'You find brand names in text. Reply with JSON only, no other text.'

judgeInstructions <- 'List every brand named in the text below. For each brand, copy the sentences about that brand. Use the brand name as people usually write it, for example Nike. Return a JSON array of objects with two keys: "brand" (one name) and "text" (the sentences as one string).\n\nText:\n'

allBrandList <- list()
for (i in 1:nrow(allResponseDF)) {
  print(paste('Judging', i, 'of', nrow(allResponseDF)))
  raw <- askLLM(paste0(judgeInstructions, allResponseDF$answer[i]),
                model = judgeModel, system = judgeSystem, temperature = 0)
  raw    <- gsub('```json|```', '', raw) # some models wrap JSON in ``` marks
  parsed <- tryCatch(fromJSON(raw), error = function(e) NULL)
  if (is.data.frame(parsed) && nrow(parsed) > 0) {
    allBrandList[[i]] <- data.frame(callID = allResponseDF$callID[i],
                                    brand  = parsed$brand,
                                    text   = parsed$text)
  } else {
    print('Could not read this one; skipping it')
  }
}

# One row per brand mention
allBrandDF <- do.call(rbind, allBrandList)
write.csv(allBrandDF, file.path(saveDir, 'brand_text.csv'), row.names = F)
head(allBrandDF)

# How many answers mention each brand?
brandCounts <- sort(table(allBrandDF$brand), decreasing = T)
brandCounts

# Keep the 6 brands mentioned most, so the charts stay readable
topBrands  <- names(brandCounts)[1:min(6, length(brandCounts))]
allBrandDF <- allBrandDF[allBrandDF$brand %in% topBrands, ]

### 5. ONE DOCUMENT PER BRAND: paste all of a brand's text together
brandDocs <- aggregate(text ~ brand, data = allBrandDF, FUN = paste, collapse = ' ')
# Curly apostrophes (you’ll) miss the stop words, so make them straight (you'll)
brandDocs$text <- gsub('‘|’', "'", brandDocs$text)
brandDocs$brand

### 6. CLEAN IT
# Brand names would top every list, so they become stop words too
brandWords      <- tolower(unlist(strsplit(topBrands, ' ')))
customStopwords <- c(stopwords('english'), brandWords, 'shoes', 'shoe', 'brand', 'brands')

cleanCorpus <- function(corpus, customStopwords){
  corpus <- tm_map(corpus, content_transformer(tolower))
  corpus <- tm_map(corpus, removeWords, customStopwords)
  corpus <- tm_map(corpus, removePunctuation)
  corpus <- tm_map(corpus, removeNumbers)
  corpus <- tm_map(corpus, stripWhitespace)
  return(corpus)
}

brandCorpus <- VCorpus(VectorSource(brandDocs$text))
brandCorpus <- cleanCorpus(brandCorpus, customStopwords)

### 7. BUILD A TERM DOCUMENT MATRIX: one row per word, one column per brand
brandTDM  <- TermDocumentMatrix(brandCorpus)
brandTDMm <- as.matrix(brandTDM)
colnames(brandTDMm) <- brandDocs$brand
head(brandTDMm)

### 8. BAR CHART: the top 10 words for each brand
allTopList <- list()
for (i in 1:ncol(brandTDMm)) {
  freq <- head(sort(brandTDMm[, i], decreasing = T), 10)
  freq <- freq[freq > 0]
  allTopList[[i]] <- data.frame(brand = colnames(brandTDMm)[i],
                                word  = names(freq),
                                freq  = freq,
                                row.names = NULL)
}
allTopDF <- do.call(rbind, allTopList)

ggplot(allTopDF, aes(x = freq, y = reorder(word, freq))) +
  geom_col(fill = 'darkgreen') +
  facet_wrap(~ brand, scales = 'free_y') +
  labs(x = 'Word count', y = '', title = 'Top words the AI uses for each brand')

### 9. COMPARISON CLOUD: words that make each brand different
comparison.cloud(brandTDMm,
                 max.words    = 100,
                 random.order = F,
                 title.size   = 1)

# End
