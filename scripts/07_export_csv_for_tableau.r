library(tidyverse)
library(here)

df <- read.csv(here("data", "england_data.csv"))

model <- lm(
  population_2020 ~ births_2020 + internal_net_2020 + international_net_2020 +
    cumulative_net_migration_15_20 + population_2015,
  data = df
)

tableau_export <- df %>%
  mutate(
    pop_change = population_2020 - population_2015,
    predicted_population = predict(model),
    residuals_population = resid(model),
    is_stressed = if_else(
      residuals_population > quantile(residuals_population, 0.75),
      "Yes", "No"
    ),
    grew_2015_2020 = if_else(pop_change > 0, "Grew", "Shrank")
  ) %>%
  select(
    ladcode20, laname, region,
    population_2020, population_2015, pop_change,
    births_2020, internal_net_2020, international_net_2020,
    cumulative_net_migration_15_20,
    predicted_population, residuals_population, is_stressed, grew_2015_2020
  )

write.csv(tableau_export, here("data", "tableau_la_dashboard.csv"), row.names = FALSE)