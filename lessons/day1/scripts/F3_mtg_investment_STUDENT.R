#' Ted Kwartler
#' Dec 11, 2026
#' Purpose: Practice how R functions work, using a fun question:
#'          is a box of Magic: The Gathering cards a good investment?
#'          Part 1 replays the original Guilds of Ravnica trade (2018).
#'          Part 2 asks the same question about Reality Fracture (2026).
#'          Almost all of the code is written for you. Fill in the 10 blanks
#'          marked ______ (each has a numbered BLANK comment with a hint).
#'          None of the blanks need you to know anything about Magic.
#' Data: TCGplayer market prices; pack odds from Wizards of the Coast

# libraries
library(triangle)
options(scipen = 999)

# Where the class data lives
dataPath <- 'https://raw.githubusercontent.com/kwartler/Vienna_Dec_26/refs/heads/main/lessons/day1/data/'

### REMINDER: the anatomy of a function
# name <- function(input1, input2 = defaultValue) {
#   if (something is TRUE) {
#     do this
#   } else {
#     do that
#   }
#   return(output)
# }
# Every blank below is one piece of this pattern.

### 0. WARM UP - one card, one price

# Card prices are bounded and skewed: you rarely sell above market and often
# sell a bit below it. Draw one sale price from a triangle distribution.
# Inputs: low and market prices. Output: one sale price.
# BLANK 1: the keyword that creates a function
# BLANK 2: what runs when the if() is FALSE
# BLANK 3: hand the result back to whoever called the function
cardPrice <- ________(low, market) {
  if (market <= low) {
    price <- market
  } ____ {
    price <- rtriangle(1, a = low, b = market, c = market)
  }
  ______(price)
}
set.seed(1234)
cardPrice(low = 3, market = 4.99)
cardPrice(low = 3, market = 4.99)   # run it again; what changes?

# BLANK 4: pass in your own market price (any number above 1)
cardPrice(low = 1, market = ____)

### 1. GUILDS OF RAVNICA (2018): 36 packs per box, $79.50 per box
guilds <- read.csv(paste0(dataPath, 'guilds_of_ravnica_10_16_18.csv'))
head(guilds)
table(guilds$rarity)   # C common, U uncommon, R rare, M mythic

# Open one classic 15 card booster pack (complete, just run it)
# Inputs: the card list and the odds. Output: a data frame of 15 cards.
crackPack <- function(cardDF, packsPerMythic = 8, packsPerFoil = 6) {
  onlyCommon   <- subset(cardDF, cardDF$rarity == 'C')
  onlyUncommon <- subset(cardDF, cardDF$rarity == 'U')
  onlyRare     <- subset(cardDF, cardDF$rarity == 'R')
  onlyMythic   <- subset(cardDF, cardDF$rarity == 'M')

  commons   <- onlyCommon[sample(1:nrow(onlyCommon), 10), ]
  uncommons <- onlyUncommon[sample(1:nrow(onlyUncommon), 3), ]

  # Flip a weighted coin: TRUE about 1 time in packsPerMythic
  mythicCheck <- sample(c(T, F), 1,
                        prob = c(1 / packsPerMythic, 1 - 1 / packsPerMythic))
  if (mythicCheck == T) {
    premium <- onlyMythic[sample(1:nrow(onlyMythic), 1), ]
  } else {
    premium <- onlyRare[sample(1:nrow(onlyRare), 1), ]
  }

  # Same idea for the foil
  foilCheck <- sample(c(T, F), 1,
                      prob = c(1 / packsPerFoil, 1 - 1 / packsPerFoil))
  if (foilCheck == T) {
    foilPool <- rbind(onlyCommon, onlyUncommon, onlyRare, onlyMythic)
    lastCard <- foilPool[sample(1:nrow(foilPool), 1), ]
  } else {
    lastCard <- onlyCommon[sample(1:nrow(onlyCommon), 1), ]
  }

  pack      <- rbind(commons, uncommons, premium, lastCard)
  pack$foil <- c(rep(F, 14), foilCheck)
  return(pack)
}
onePack <- crackPack(guilds)
onePack

# What can we actually sell the pack for?
# Cards under $1 are bulk (dealers pay about $5 per 1,000 cards) and the
# marketplace keeps about 15% of every sale.
# Inputs: one pack plus three inputs with defaults. Output: the pack's value.
# BLANK 5: loop over every row (card) in the pack
# BLANK 6: hand the total back
packValue <- function(pack, sellFee = 0.15, bulkCutoff = 1, bulkPrice = 0.005) {
  values <- numeric(nrow(pack))
  for (i in 1:______(pack)) {
    values[i] <- cardPrice(pack$low[i], pack$market[i])
  }
  netValues <- ifelse(values >= bulkCutoff, values * (1 - sellFee), bulkPrice)
  ______(sum(netValues))
}
packValue(onePack)                                # uses the defaults
packValue(onePack, sellFee = 0, bulkCutoff = 0)   # at market, no frictions

# BLANK 7: override a default. What if the marketplace kept 30%?
packValue(onePack, sellFee = ____)

# Open a whole box (complete). packFun is the function that opens one pack.
# Passing a function into a function lets openBox() work for any set.
# Inputs: card list, a pack function, number of packs. Output: value of each pack.
openBox <- function(cardDF, packFun, nPacks = 36, ...) {
  packValues <- numeric(nPacks)
  for (i in 1:nPacks) {
    onePack       <- packFun(cardDF, ...)
    packValues[i] <- packValue(onePack)
  }
  return(packValues)
}

# BLANK 8: which function opens one Guilds of Ravnica pack? (no quotes, no brackets)
oneBox <- openBox(guilds, ______, nPacks = 36)
oneBox
sum(oneBox)
sum(oneBox) - 79.50   # profit or loss on this one box

# One box is one draw. Simulate many boxes to see the range of outcomes (complete).
# Output: one row per box with revenue and profit.
simulateBoxes <- function(cardDF, packFun, nBoxes = 100, nPacks = 36, boxCost = 79.50, ...) {
  revenue <- numeric(nBoxes)
  for (j in 1:nBoxes) {
    revenue[j] <- sum(openBox(cardDF, packFun, nPacks, ...))
    cat('.')
  }
  out <- data.frame(boxID   = 1:nBoxes,
                    revenue = revenue,
                    profit  = revenue - boxCost)
  return(out)
}
set.seed(2018)
guildsSim <- simulateBoxes(guilds, crackPack, nBoxes = 100, nPacks = 36, boxCost = 79.50)
summary(guildsSim$revenue)

plot(density(guildsSim$revenue), main = 'Guilds of Ravnica: revenue per box',
     xlab = 'Net revenue per box (USD)')
abline(v = 79.50, col = 'red')
abline(v = mean(guildsSim$revenue), col = 'blue')

# Share of boxes that lost money
mean(guildsSim$profit < 0)

### 2. DECISION FUNCTIONS (complete)

# The most you should pay per box to make money in `confidence` share of boxes
maxBid <- function(revenue, confidence = 0.8) {
  bid <- quantile(revenue, probs = 1 - confidence, names = F)
  return(bid)
}
maxBid(guildsSim$revenue)   # default: 80% confidence

# BLANK 9: how sure do YOU want to be? Pick a confidence between 0 and 1
maxBid(guildsSim$revenue, confidence = ___)

# Compare opening the box with not opening it
compareStrategies <- function(sims, boxCost, sealedPrice, packPrice, nPacks, sellFee = 0.15) {
  sealedNet <- sealedPrice * (1 - sellFee)
  looseNet  <- nPacks * packPrice * (1 - sellFee)
  out <- data.frame(strategy       = c('Open and sell singles',
                                       'Sell the box sealed',
                                       'Sell the packs one at a time'),
                    expectedProfit = round(c(mean(sims$revenue) - boxCost,
                                             sealedNet - boxCost,
                                             looseNet - boxCost), 2),
                    chanceOfLoss   = c(mean(sims$revenue < boxCost),
                                       as.numeric(sealedNet < boxCost),
                                       as.numeric(looseNet < boxCost)))
  return(out)
}

### 3. REALITY FRACTURE (2026): 30 Play Boosters per box
rf     <- read.csv(paste0(dataPath, 'reality_fracture_play_booster.csv'))
odds   <- read.csv(paste0(dataPath, 'play_booster_collation.csv'))
sealed <- read.csv(paste0(dataPath, 'reality_fracture_sealed_prices.csv'))
head(rf)
odds

# This price list only has a market price. Add a low price so cardPrice() works.
addLowPrice <- function(cardDF, discount = 0.25) {
  cardDF$low <- round(cardDF$market * (1 - discount), 2)
  return(cardDF)
}
rf <- addLowPrice(rf)

# Wizards publishes some odds only as "<1%"; use half a percent
odds$probability[is.na(odds$probability)] <- 0.005

# A Play Booster is built slot by slot; each slot has its own odds (complete)
openSlot <- function(cardDF, slotOdds) {
  pick    <- sample(1:nrow(slotOdds), 1, prob = slotOdds$probability)
  outcome <- slotOdds[pick, ]
  pool    <- subset(cardDF, cardDF$rarity == outcome$rarity &
                            cardDF$treatment == outcome$treatment &
                            cardDF$echoed == (outcome$slot == 'echoed_pair'))
  nCards  <- outcome$cards_in_slot
  cards   <- pool[sample(1:nrow(pool), nCards, replace = nrow(pool) < nCards), ]
  cards$foil <- rep(outcome$foil == 'yes', nCards)
  cards$slot <- rep(outcome$slot, nCards)
  return(cards)
}

# Loop over every slot to build one pack (complete)
openPlayBooster <- function(cardDF, odds) {
  slots       <- unique(odds$slot)
  allSlotList <- list()
  for (i in 1:length(slots)) {
    slotOdds         <- subset(odds, odds$slot == slots[i])
    allSlotList[[i]] <- openSlot(cardDF, slotOdds)
  }
  allSlotDF <- do.call(rbind, allSlotList)
  return(allSlotDF)
}
set.seed(2026)
rfPack <- openPlayBooster(rf, odds)
rfPack[, c('name', 'rarity', 'treatment', 'foil', 'market')]
packValue(rfPack)

# The same openBox() and simulateBoxes() work: just pass a different pack function
boxCost     <- 100      # estimated distributor price per box, Nov 2026
sealedPrice <- sealed$market_price_usd[sealed$product == 'Reality Fracture - Play Booster Display']
packPrice   <- sealed$market_price_usd[sealed$product == 'Reality Fracture - Play Booster']

# BLANK 10: which function opens one Reality Fracture pack?
set.seed(2026)
rfSim <- simulateBoxes(rf, ______________, nBoxes = 100, nPacks = 30,
                       boxCost = boxCost, odds = odds)
summary(rfSim$revenue)

plot(density(rfSim$revenue), main = 'Reality Fracture: revenue per box',
     xlab = 'Net revenue per box (USD)', xlim = c(0, max(boxCost, rfSim$revenue) * 1.1))
abline(v = boxCost, col = 'red')
abline(v = mean(rfSim$revenue), col = 'blue')

mean(rfSim$profit < 0)
maxBid(rfSim$revenue)

### 4. THEN VS NOW - the decision (complete, just run it)
# 2018: assume a sealed box resold near what we paid and packs sold at $3.99 retail
compareStrategies(guildsSim, boxCost = 79.50, sealedPrice = 79.50,
                  packPrice = 3.99, nPacks = 36)
compareStrategies(rfSim, boxCost = boxCost, sealedPrice = sealedPrice,
                  packPrice = packPrice, nPacks = 30)

# Cost per pack then and now
79.50 / 36
boxCost / 30

# 100 boxes of Reality Fracture, opened and sold as singles
100 * mean(rfSim$profit)

# Question for your team: what would you do with 100 boxes, and why?

# End
