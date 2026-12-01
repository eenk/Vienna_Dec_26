#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: Retrieval augmented generation (RAG): find the closest movies to a question and hand them to an LLM
#' Data: personalFiles/vectorEmbeddings.csv and movieDB.csv from H_rag_build_vectors.R

# Libraries
library(httr)
library(jsonlite)

# Same askLLM() as E_openrouter_basics.R
askLLM <- function(prompt,
                   model       = 'openai/gpt-4o-mini',
                   system      = NULL,
                   temperature = 0.7,
                   maxTokens   = 512,
                   key         = Sys.getenv('OPENROUTER_API_KEY')){
  if (is.null(system)) {
    msgs <- list(list(role = 'user', content = prompt))
  } else {
    msgs <- list(list(role = 'system', content = system),
                 list(role = 'user',   content = prompt))
  }
  body <- list(model       = model,
               messages    = msgs,
               temperature = temperature,
               max_tokens  = maxTokens)
  resp <- POST('https://openrouter.ai/api/v1/chat/completions',
               add_headers(Authorization  = paste('Bearer', key),
                           `Content-Type` = 'application/json'),
               body = toJSON(body, auto_unbox = T))
  if (status_code(resp) == 200) {
    answer <- content(resp)$choices[[1]]$message$content
  } else {
    warning(paste('Status', status_code(resp), 'from', model, ':', content(resp)$error$message))
    answer <- NA
  }
  return(answer)
}

# Turn a vector of text into embeddings; returns one row per text
getEmbeddings <- function(textVec,
                          model = 'openai/text-embedding-3-small',
                          key   = Sys.getenv('OPENROUTER_API_KEY')){
  body <- list(model = model, input = as.list(textVec))
  resp <- POST('https://openrouter.ai/api/v1/embeddings',
               add_headers(Authorization  = paste('Bearer', key),
                           `Content-Type` = 'application/json'),
               body = toJSON(body, auto_unbox = T))
  if (status_code(resp) == 200) {
    rows         <- content(resp)$data
    embeddingMat <- list()
    for(i in 1:length(rows)){
      embeddingMat[[i]] <- unlist(rows[[i]]$embedding)
    }
    embeddingMat <- do.call(rbind, embeddingMat)
  } else {
    stop(paste('Status', status_code(resp), ':', content(resp)$error$message))
  }
  return(embeddingMat)
}

# Cosine similarity between two numeric vectors
cosineSim <- function(a, b){
  simScore <- sum(a * b) / (sqrt(sum(a^2)) * sqrt(sum(b^2)))
  return(simScore)
}

# Inputs
userPrompt <- 'How did Godzilla Minus Zero do at the box office in its opening weekend?'
topN       <- 3
sysPromptRAG <- "You are a helpful, knowledgeable AI assistant. Answer the user's question accurately and concisely using only the information provided below:\n\n"

# Without RAG: the model only has what it learned in training
noRAG <- askLLM(userPrompt)
cat(noRAG)

# Read in our "vector database"
docVectors <- as.matrix(read.csv('personalFiles/vectorEmbeddings.csv'))
movies     <- read.csv('personalFiles/movieDB.csv')

# Turn the question into a vector with the same embedding model
userVector <- getEmbeddings(userPrompt)[1, ]

# Score every movie against the question and keep the closest topN
allSimilarities <- apply(docVectors, 1, cosineSim, userVector)
idx             <- order(allSimilarities, decreasing = T)[1:topN]
relevantMovies  <- movies[idx, ]
relevantMovies[, c('title', 'releaseYr')]

# Augment the prompt with the retrieved documents
ragPrompt <- paste(userPrompt, '\n\n', toJSON(relevantMovies, pretty = T))

# With RAG
ragResponse <- askLLM(ragPrompt, system = sysPromptRAG)
cat(ragResponse)

# End
