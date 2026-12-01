#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: A prompt chain: four "agents" with different system prompts hand work to each other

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

# Agents are the same model with different instructions
productOwnerSystem    <- 'You are a product owner writing a functional specification. You write detailed specifications but no code.'
programmerSystem      <- 'You are an expert R programmer. You receive a functional specification from the product owner and write R code to accomplish it.'
codeQCSystem          <- 'You are an expert R programmer focused on code quality and testing. Write a functional test for the R code below.'
technicalWriterSystem <- 'You are a technical writer. Write technical documentation for this function and its unit tests.'

# The task
productOwnerTask <- "Write a functional specification for an R function that accepts a number and divides it by Euler's number."

# Product owner writes the spec
functionalSpec <- askLLM(productOwnerTask, system = productOwnerSystem)
cat(functionalSpec)

# Programmer turns the spec into code
rCode <- askLLM(functionalSpec, system = programmerSystem)
cat(rCode)

# QC writes a test for the code
qcCode <- askLLM(rCode, system = codeQCSystem)
cat(qcCode)

# Technical writer documents the team's work
teamEffort <- paste(functionalSpec, rCode, qcCode, sep = '\n\n')
techDoc    <- askLLM(teamEffort, system = technicalWriterSystem, maxTokens = 1024)
cat(techDoc)

# End
