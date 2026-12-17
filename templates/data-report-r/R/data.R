# Sample experimental benchmark datasets for multi-pattern string matching
library(tidyr)

df1 <- data.frame(
  N = c(10000, 30000, 100000, 300000, 1000000, 3000000, 10000000),
  `Naive Search` = c(20.36, 61.24, 203.87, 623.08, 2059.06, 5963.37, 19758.71),
  `Standard Trie` = c(0.031, 0.073, 0.218, 0.631, 2.101, 6.128, 20.380),
  `Maximal Munch` = c(0.030, 0.072, 0.222, 0.653, 2.209, 6.205, 20.588),
  `Aho-Corasick` = c(0.011, 0.027, 0.077, 0.200, 0.700, 1.874, 6.232),
  check.names = FALSE
) |>
  pivot_longer(cols = -N, names_to = "Algorithm", values_to = "Time")

df2 <- data.frame(
  K = c(1000, 3000, 5000, 10000, 30000, 50000),
  `Naive Search` = c(202.38, 605.44, 1011.41, 2026.58, 6059.40, 10299.27),
  `Standard Trie` = c(1.440, 1.769, 1.874, 2.061, 2.453, 2.715),
  `Maximal Munch` = c(1.464, 1.792, 1.895, 2.057, 2.440, 2.682),
  `Aho-Corasick` = c(0.500, 0.552, 0.591, 0.659, 0.787, 0.905),
  check.names = FALSE
) |>
  pivot_longer(cols = -K, names_to = "Algorithm", values_to = "Time")
