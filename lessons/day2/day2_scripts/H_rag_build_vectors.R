#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: Build a small "vector database" of movies for a RAG workflow with OpenRouter embeddings
#' Data: teaching-datasets finalMovie.json plus one November 2026 release added below

# Libraries
library(httr)
library(jsonlite)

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

# Data
movieDB <- fromJSON('https://raw.githubusercontent.com/kwartler/teaching-datasets/refs/heads/main/finalMovie.json')
head(movieDB)

# Add a movie released after the models were trained; this is the "contemporary" information
newMovie <- data.frame(title     = 'Godzilla Minus Zero',
                       overview  = 'Released in North America by GKIDS on November 6, 2026. It opened with an estimated $31.6 million from 3,254 screens, the biggest opening for a foreign-language live-action film in domestic box office history, beating Hero ($17.8 million, 2004).',
                       director  = 'Takashi Yamazaki',
                       genres    = 'Action Adventure Drama Horror Sci-Fi',
                       tagline   = '',
                       releaseYr = 2026)
movieDB <- rbind(movieDB, newMovie)
tail(movieDB, 2)

# Each movie becomes one JSON text document, keeping the column names for context
movieDocs <- vector()
for(i in 1:nrow(movieDB)){
  movieDocs[i] <- toJSON(movieDB[i, ], pretty = T)
}
movieDocs[1]

# Embed the documents in batches of 100 instead of 1,000+ single calls
batches    <- split(1:length(movieDocs), ceiling(1:length(movieDocs) / 100))
docVectors <- list()
for(j in 1:length(batches)){
  print(paste('batch', j, 'of', length(batches)))
  docVectors[[j]] <- getEmbeddings(movieDocs[batches[[j]]])
}
docVectors <- do.call(rbind, docVectors)
dim(docVectors)
docVectors[1:5, 1:10]

# Save the vectors and the matching documents; together they are our "vector database"
write.csv(docVectors, 'personalFiles/vectorEmbeddings.csv', row.names = F)
write.csv(movieDB, 'personalFiles/movieDB.csv', row.names = F)

# End
