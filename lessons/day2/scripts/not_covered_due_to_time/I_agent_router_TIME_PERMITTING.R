#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: TIME PERMITTING. An agent router: a manager model answers directly or hands coding tasks to a coding model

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

# Inputs
userPrompt <- 'Using the following text, write code to make a word cloud. The text is: I love this course, it has been so hard but fun. I will bring this love of NLP back to my role for more fun.'
#userPrompt <- 'What is the capital of Brazil?'
#userPrompt <- 'Write ggplot2 code to make a scatter plot of 100 random numbers with the title 100 random values.'
managerModel <- 'openai/gpt-4o-mini'
codingModel  <- 'moonshotai/kimi-k2.7-code'

# The manager decides: answer directly or route to the coding agent
managerSystem <- "You are a product manager AI assistant. You cannot write code. If the user's request is about writing code or programming in R, respond only with 'CODE_TASK: ' followed by a precise functional specification of the R coding task. If the request is not about coding, answer it directly and concisely."
managerResponse <- askLLM(userPrompt, model = managerModel, system = managerSystem)
cat(managerResponse)

# Route the task
if (grepl('CODE_TASK:', managerResponse)) {
  codingSystem <- 'You are an expert R programmer. Write a complete, runnable R script for the request. Put the code in one markdown code block (``` ... ```) with no text outside it. Do not use install.packages(); only call library() when needed. Print or display any final output.'
  codingResponse <- askLLM(managerResponse, model = codingModel, system = codingSystem, maxTokens = 2048)

  # Keep only the lines between the ``` fences
  codeLines <- strsplit(codingResponse, '\n')[[1]]
  fences    <- grep('```', codeLines)
  if (length(fences) != 2) {
    stop(paste('Unexpected format from the coding model:', codingResponse))
  } else {
    onlyCode <- paste(codeLines[(fences[1] + 1):(fences[2] - 1)], collapse = '\n')
  }

  # Save the generated script
  fileName <- paste0('personalFiles/CODE_TASK_', format(Sys.time(), '%Y%m%d_%H%M%S'), '.R')
  writeLines(onlyCode, fileName)
  cat(onlyCode)

  # Running model-written code automatically is risky: nobody has reviewed it, and it runs with
  # your permissions on your files. Read it first, then run the next line yourself.
  source(fileName)
} else {
  print('No coding needed; the manager answered directly.')
}

# End
