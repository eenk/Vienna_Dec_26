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
| `F2_triangle_example.R` | Investment simulation warm up: the triangle distribution |
| `F3_NonTraditionalMkts.R` | Guilds of Ravnica: open a pack, value it, simulate 100 boxes and compare with the box price |
| `F4_reality_fracture.R` | Reality Fracture: the same simulation, then the box we opened in class |
| `F_Z_crackPack.R`, `F_Z_cardValues.R` | The two functions the F3 and F4 scripts load, to read along |
| `G_consumer_credit_training.R` | LendingClub credit risk: treat the variables and fit a cross-validated logistic regression with caret; explore the cutoff |
| `H_consumer_credit_scoring.R` | Score new LendingClub notes and plot risk vs. reward to pick loans to fund |

Decks: `lessons/day1/A_DM_Workflow_Preprocessing.pptx` for the A script; `lessons/day1/B_Decision_Trees.pptx` and `C_RandomForests.pptx` for the B and C scripts; `lessons/day1/E_writing_r_functions.pptx` for the E script; `lessons/day1/F_investment_sim_mtg.pptx` for the F scripts; `lessons/day1/G_ConsumerCredit.pptx` for the G and H scripts.

## Investment simulation (Magic: The Gathering)

Is a box of Magic cards a good investment? `crackPack()` opens a pack with the right rarities and `cardValues()` prices each card. F3 simulates 100 boxes of Guilds of Ravnica; F4 does the same for Reality Fracture and compares the box opened in class (entered through the class form). Card lists are in [kwartler/teaching-datasets](https://github.com/kwartler/teaching-datasets).
