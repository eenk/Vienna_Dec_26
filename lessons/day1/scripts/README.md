# Day 1 scripts

R scripts for Day 1, lettered in the order we use them in class.

| Script | Purpose |
|--------|---------|
| `A_data_preprocessing_engineering.R` | Donor Bureau preprocessing: vtreat plans for categorical and numeric outcomes, a third-party data join, and a first logistic regression |
| `B_bank_loans_decision_tree.R` | Decision trees on bank marketing data: an overfit full tree, then a caret tree tuned on cp |
| `C_bank_loans_random_forest.R` | Random forests on balanced bank marketing data: caret, randomForest with 3, 100 and 500 trees, OOB error, and ranger |
| `D_inn_hotels_challenge_STUDENT.R` | INN Hotels cancellations challenge: fill in the blanks to treat the data and compare logistic regression, decision tree and random forest models |
| `D_inn_hotels_challenge_KEY.R` | Completed challenge, shared for independent study |
| `E_inn_hotels_functions_STUDENT.R` | Writing R functions: refactor the INN Hotels challenge into reusable functions (fill in the blanks) |
| `F1_sample_w_probs.R` | Investment simulation warm up: `sample()` with probability weights |
| `F2_triangle_example.R` | Investment simulation warm up: the triangle distribution for card prices |
| `F3_mtg_investment_STUDENT.R` | Investment simulation: practice function mechanics (`function()`, inputs, defaults, `if`/`else`, `return()`, loops, passing a function in) by filling in 10 blanks; the Magic logic is already written |
| `F4_class_pack_opening.R` | In class: price the real pulls from the booster box and compare them with simulated packs |
| `F_mtg_functions.R` | Every investment simulation function in one file; `source()` it if you fall behind |
| `G_consumer_credit_training.R` | LendingClub credit risk: treat the variables and fit a cross-validated logistic regression with caret; explore the cutoff |
| `H_consumer_credit_scoring.R` | Score new LendingClub notes and plot risk vs. reward to pick loans to fund |

Decks: `lessons/day1/A_DM_Workflow_Preprocessing.pptx` for the A script; `lessons/day1/B_Decision_Trees.pptx` and `C_RandomForests.pptx` for the B and C scripts; `lessons/day1/E_writing_r_functions.pptx` for the E script; `lessons/day1/F_investment_sim_mtg.pptx` for the F scripts; `lessons/day1/G_ConsumerCredit.pptx` for the G and H scripts.

## Investment simulation (Magic: The Gathering)

Day 1 lab that follows the writing functions block. Students build small R functions that open a booster pack, price it, open a box and simulate many boxes. Then they use the simulation to decide whether a box of cards is a good investment. We replay the original 2018 trade (100 boxes of Guilds of Ravnica at $79.50) and ask the same question about Reality Fracture in 2026. After that, the class opens a real Play Booster Display and compares the pulls with the simulation.

Data is in [`../data/`](../data/).

### Functions

| Function | Job |
|----------|-----|
| `cardPrice(low, market)` | One sale price for one card, drawn from a triangle distribution between the low price and market |
| `crackPack(cardDF, packsPerMythic, packsPerFoil)` | Opens a classic 15 card pack (2018 structure) |
| `packValue(pack, sellFee, bulkCutoff, bulkPrice)` | Net value of a pack after selling below market, bulk and fees |
| `openBox(cardDF, packFun, nPacks, ...)` | Opens a box with whichever pack function it is given |
| `simulateBoxes(cardDF, packFun, nBoxes, nPacks, boxCost, ...)` | Repeats `openBox()` and returns revenue and profit per box |
| `maxBid(revenue, confidence)` | The most to pay per box for a given chance of profit |
| `compareStrategies(...)` | Opening the box against selling it sealed or selling the packs |
| `addLowPrice(cardDF, discount)` | Adds a low price when a list only has market prices |
| `openSlot(cardDF, slotOdds)`, `openPlayBooster(cardDF, odds)` | Build a 2026 Play Booster slot by slot from the odds file |

### Assumptions to discuss
- Sale prices are drawn between the low and market price, most often near market. Reality Fracture only has market prices, so the low price is market less 25% (`addLowPrice()`).
- Cards under $1 sell as bulk at $5 per 1,000; the marketplace keeps 15% of each sale.
- Foils are priced like non-foils, so foil value is slightly understated.
- Odds that Wizards lists only as "<1%" are set to 0.5%. The echoed pair slot draws its three cards from the echoed pair cards of the chosen rarity.
- Special Guests cards (1 in 55 packs) are a separate set and are not in the price list.
- The $100 wholesale price is an estimate for a 100 box order, not a quote.

### Running the pack opening
1. Before opening, each student writes a guess for their pack's market value in a copy of `class_predictions_template.csv`.
2. While opening, record each card's collector number (bottom left of the card) in a copy of `class_pulls_template.csv`. Enter tokens as `T` and mark foils `yes`.
3. Point the two `read.csv()` lines in `F4_class_pack_opening.R` at the filled in files and run it. The script lists the best pack, the closest guess, and where the class box falls among the simulated boxes.
