#' Author: Ted Kwartler
#' Date: Dec 12, 2026
#' Purpose: Reality Fracture: simulate a box with the same functions,
#'          then compare it to the box we opened in class
#'

# libraries
library(triangle)
library(dplyr)
library(devtools)

# "Open" a pack with the correct card rarities function
crackPack <- "https://raw.githubusercontent.com/kwartler/Harvard_DataMining_Business_Student/refs/heads/master/Lessons/J_CreditModeling/scripts/Z_crackPack.R"
source_url(crackPack)

# Get card values accounting for distribution by rarity type
cardValues <- "https://raw.githubusercontent.com/kwartler/Harvard_DataMining_Business_Student/refs/heads/master/Lessons/J_CreditModeling/scripts/Z_cardValues.R"
source_url(cardValues)

# Card list with TCGplayer low, mid and high prices (via tcgcsv.com)
cards <- read.csv("https://github.com/kwartler/teaching-datasets/raw/refs/heads/main/reality_fracture_HML.csv")

# Examine
head(cards)
table(cards$R)

# "Open" a pack
# Today's packs are built differently from 2018, so this is an approximation:
# about 1 pack in 7 has a mythic
# New sets, foil should be done by rarity which would mean revising the functions
onePack <- crackPack(cards, packsPerMythic = 7, packsPerFoil = 6)

# Value the pack
packVals <- cardValues(onePack, verbose = T)
packVals
sum(packVals$TCGdistPrice)

# Open 100 boxes of 30 packs
boxes <- list()
for(j in 1:100){
  cat('box')
  eachPackValue <- vector()
  for(i in 1:30){
    onePack <- crackPack(cards, packsPerMythic = 7, packsPerFoil = 6)
    packVals <- cardValues(onePack, verbose = F)
    eachPackValue[i] <- packVals

    cat('.')
  }
  boxes[[j]] <- data.frame(boxID = rep(j,30),
                           packID = 1:30,
                           packVal = eachPackValue)
  print(j)
}

# Change to a data frame
boxes <- do.call(rbind, boxes)

# Aggregate
totalRevenue <- aggregate(packVal~boxID, boxes, sum)

# What a box costs (TCGplayer market price for a Play Booster Display, Nov 2026)
boxPrice <- 119.75

plot(density(totalRevenue$packVal), main='Reality Fracture')
abline(v = boxPrice, col = "red")
abline(v = mean(totalRevenue$packVal), col = "blue")

# Percent of boxes below cost
length(subset(totalRevenue$packVal,
              totalRevenue$packVal <= boxPrice)) / nrow(totalRevenue)

# The box we opened in class: collector numbers from the class form
# Backup: a simulated class opening in the same layout as the form
# pulls <- read.csv('https://raw.githubusercontent.com/kwartler/Vienna_Dec_26/refs/heads/main/lessons/day1/data/class_pulls_example.csv')
pulls <- read.csv("https://docs.google.com/spreadsheets/d/1XoeIth0rZ3DCif2WAUECVQeWZArobTCJJrJm8SrZXmE/gviz/tq?tqx=out:csv&sheet=Form%20Responses%201")
classNumbers <- trimws(unlist(strsplit(pulls[,4], ",")))

# Foils were entered with an f, like 145f: note them, then drop the f to look the card up
isFoil       <- grepl("f$", classNumbers, ignore.case = T)
classNumbers <- sub("f$", "", classNumbers, ignore.case = T)

# Look up each card and mark its foil status; tokens (T) and typos are dropped
classCards      <- cards[match(classNumbers, cards$number), ]
classCards$foil <- isFoil
classCards      <- classCards[!is.na(classCards$R), ]

# Value our box the same way
classBox <- cardValues(classCards, verbose = F)
classBox

abline(v = classBox, col = "darkgreen")

# Percent of simulated boxes worth less than ours
length(subset(totalRevenue$packVal,
              totalRevenue$packVal <= classBox)) / nrow(totalRevenue)

# End
