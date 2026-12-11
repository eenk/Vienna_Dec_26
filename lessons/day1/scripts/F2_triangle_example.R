#' Ted Kwartler
#' Dec 11, 2026
#' Purpose: Create an example of the triangle distribution

# Install and load triangle library
library(triangle)

# Define distribution parameters
a <- 1  # Minimum
b <- 10 # Maximum
c <- 5  # Mode

# Create triangle distribution object
dist <- rtriangle(10000,a, b, c)

# Quick plot
plot(hist(dist))

# Define distribution parameters
a <- 1  # Minimum
b <- 10 # Maximum
c <- 3  # Mode

# Create triangle distribution object
dist <- rtriangle(10000,a, b, c)

# Quick plot
plot(hist(dist))

# End
