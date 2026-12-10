# Day 1 data

Data for the Magic: The Gathering investment simulation (deck `F_investment_sim_mtg.pptx`, scripts `scripts/F1` to `F4`). The scripts read these files from their GitHub raw URLs, so they run without cloning the repo.

| File | What it is |
|------|------------|
| `guilds_of_ravnica_10_16_18.csv` | 2018 price list: name, rarity, low, market, high |
| `reality_fracture_play_booster.csv` | The 417 cards and tokens that can appear in a Play Booster: name, rarity, collector number, treatment, echoed pair flag, market price |
| `play_booster_collation.csv` | Each Play Booster slot, its possible outcomes and the published odds |
| `reality_fracture_sealed_prices.csv` | Sealed product prices (Play Booster $5.23, Play Booster Display $119.75) |
| `reality_fracture_prices_all.csv` | All 470 singles, including Collector Booster exclusives (reference only) |
| `class_pulls_template.csv`, `class_predictions_template.csv` | Blank sheets for the live pack opening |
| `class_pulls_example.csv`, `class_predictions_example.csv` | A simulated box, so `F4_class_pack_opening.R` runs before class |

Prices: [TCGplayer Reality Fracture price guide](https://www.tcgplayer.com/categories/trading-and-collectible-card-games/magic-the-gathering/price-guides/reality-fracture), Near Mint market prices, retrieved November 1, 2026. Pack contents and odds: [Collecting Reality Fracture](https://magic.wizards.com/news/feature/collecting-reality-fracture), Wizards of the Coast. Treatment card counts: [Reality Fracture Collector's Guide](https://realityfracture.wiki/guides/collecting/). 2018 prices: Guilds of Ravnica list from [kwartler/teaching-datasets](https://github.com/kwartler/teaching-datasets), October 16, 2018.
