# Day 2 scripts

R scripts for Day 2, lettered in the order we use them in class.

| Script | Purpose |
|--------|---------|
| `AA_ggplot_echarts4r.R` | The same scatter plot as a static ggplot2 chart and an interactive echarts4r chart, on diabetes data from teaching-datasets |
| `AA_flexdashboard_example_master_track.Rmd` | Reference for the Master track post-module: a flexdashboard with echarts4r charts and a DT table. Not covered in class; knit it to HTML to see the layout |
| `B_resume_bias_modeling.R` | Bias lab (after the bias deck): build a resume screening model from resume text with gender and age removed, check it for bias with a fairmodels fairness check, then model gender and age from the same inputs to find the proxy terms. Data: `HR Hiring (Bias & Fairness).csv` from teaching-datasets |
| `E_openrouter_basics.R` | Call large language models through the OpenRouter API: list models and prices, send one request, read the JSON response, wrap it in `askLLM()`, and ask several models the same question |
| `F_nlp_airbnb_bag_of_words.R` | Bag of words on Boston Airbnb reviews: download the data from GitHub (or read the backup in `lessons/day2/data`), keyword scanning, cleaning, the DTM, term frequency, word association, a bigram word cloud, commonality and comparison clouds for top vs lower rated listings, and bing and NRC sentiment with a radar chart |
| `G_geo_brand_activity.R` | GEO brand activity: pick a brand and competitors, ask 5 models 10 questions twice (100 OpenRouter calls, saved to `personalFiles/GEO_responses_<yourBrand>/` as you go), measure visibility with keyword scanning, bag of words (top words and a word cloud), score every answer with a second LLM as analyst, and check an LLM drafted brief against your numbers. Ends with the questions for your submission |
| `GZ_BASIC_geo_brand_activity.R` | BASIC GEO activity: ask one model the same shoe question 100 times (saved to a new time-stamped folder in `personalFiles/`), use a second model to pull out what each answer says about each brand, then compare the top brands with a bar chart of top words and a comparison cloud |
| `H_rag_build_vectors.R` | RAG part 1: embed about 1,000 movie descriptions (plus a November 2026 release the models have not seen) with OpenRouter's embeddings endpoint and save the "vector database" to `personalFiles/` |
| `H_rag_query.R` | RAG part 2: ask about the new movie without RAG, then retrieve the 3 closest movies by cosine similarity and ask again with them in the prompt |
| `I_prompt_chain.R` | A prompt chain: product owner, programmer, QC and technical writer agents hand work to each other |
| `I_agent_router_TIME_PERMITTING.R` | Time permitting: a manager model answers directly or routes coding tasks to a coding model, then saves and runs the generated script (read it before running) |
| `world_ai_regulation_map.R` | Instructor only: draws the world AI regulation map used in the AI ethics deck |

The deck for the visualization demo is `lessons/day2/AA_ggplot_echarts4r.pptx`.

The deck for the OpenRouter block is `lessons/day2/E_openrouter_apis_TK.pptx`. Store your key as described in [`keys.example.md`](../../../keys.example.md) before running the script.

The deck for the NLP block is `lessons/day2/F_nlp_bag_of_words.pptx`.
