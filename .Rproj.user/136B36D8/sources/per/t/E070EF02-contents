library(tidyverse)
library(here)

# Load data from 
pop_data      <- read.csv(here('data', 'MYEB1_detailed_population_estimates_series_UK_(2020_geog20).csv'))
change_data   <- read.csv(here('data', 'MYEB2_detailed_components_of_change_series_EW_(2020_geog20).csv'))
summary_data  <- read.csv(here('data', 'MYEB3_summary_components_of_change_series_UK_(2020_geog20).csv'))
region_lookup <- read.csv(here('data', 'UK_LA_Region_Lookup.csv'))

# Inspect raw data before cleaning
head(pop_data)
head(change_data)
head(summary_data)
head(region_lookup)

#Pre-process and Aggregate to Local Authority level
pop_uncollapsed <- pop_data %>%
  rename_with(~ str_trim(str_to_lower(.x))) %>%
  filter(age <= 5)

pop_clean <- pop_uncollapsed %>%
  group_by(ladcode20) %>%
  summarise(
    population_2020 = sum(population_2020, na.rm = TRUE),
    population_2015 = sum(population_2015, na.rm = TRUE), 
    .groups = 'drop'
  )

head(pop_uncollapsed %>% select(ladcode20, laname20, sex, age, population_2020))
head(pop_clean)

#Summarise change data by local authority
change_clean <- change_data %>%
  rename_with(~ str_trim(str_to_lower(.x))) %>%
  group_by(ladcode20) %>%
  summarise(
    births_2020 = sum(births_2020, na.rm = TRUE),
    internal_net_2020 = sum(internal_net_2020, na.rm = TRUE),
    international_net_2020 = sum(international_net_2020, na.rm = TRUE),
    .groups = 'drop'
  )

head(change_clean)

#Summarise summary data by local authority
summary_clean <- summary_data %>%
  rename_with(~ str_trim(str_to_lower(.x))) %>%
  rename(ladcode20 = lacode20) %>% 
  group_by(ladcode20) %>%
  summarise(
    cumulative_net_migration_15_20 = sum(
      internal_net_2015 + 
      internal_net_2016 + 
      internal_net_2017 + 
      internal_net_2018 + 
      internal_net_2019 + 
      internal_net_2020, 
      na.rm = TRUE
    ),
    .groups = 'drop'
  )

head(summary_clean)

# Clean Lookup Table - checking naming conventions
lookup_clean <- region_lookup %>%
  rename_with(~ str_trim(str_to_lower(.x))) %>%
  select(lad20cd, rgn20nm, lad20nm) %>% 
  rename(ladcode20 = lad20cd, region = rgn20nm, laname = lad20nm) %>%
  distinct(ladcode20, .keep_all = TRUE)

head(lookup_clean)

# Safety checks: keep valid join keys before merge
stopifnot("ladcode20" %in% names(lookup_clean))
stopifnot(sum(is.na(lookup_clean$ladcode20) | lookup_clean$ladcode20 == "") == 0)

# Merge all data sources together
england_data <- lookup_clean %>%
  inner_join(pop_clean, by = "ladcode20") %>%
  inner_join(change_clean, by = "ladcode20") %>%
  inner_join(summary_clean, by = "ladcode20") %>% 
  mutate(
    population_2020 = replace_na(population_2020, 0),
    population_2015 = replace_na(population_2015, 0),
    births_2020 = replace_na(births_2020, 0),
    internal_net_2020 = replace_na(internal_net_2020, 0),
    international_net_2020 = replace_na(international_net_2020, 0),
    cumulative_net_migration_15_20 = replace_na(cumulative_net_migration_15_20, 0),
    total_net_migration_2020 = internal_net_2020 + international_net_2020
  ) %>%
  select(
    ladcode20,
    region,
    laname,
    population_2020,
    population_2015,
    births_2020,
    internal_net_2020,
    international_net_2020,
    total_net_migration_2020,
    cumulative_net_migration_15_20
  )

# Safety checks: ensure identifier key survives cleaning
stopifnot("ladcode20" %in% names(england_data))
stopifnot(sum(is.na(england_data$ladcode20) | england_data$ladcode20 == "") == 0)
stopifnot(!any(duplicated(england_data$ladcode20)))

head(england_data)
summary(england_data[, c(
  'population_2020',
  'population_2015',
  'births_2020',
  'internal_net_2020',
  'international_net_2020',
  'total_net_migration_2020',
  'cumulative_net_migration_15_20'
)])

# Save and Verify
write.csv(england_data, here('data', 'england_data.csv'), row.names = FALSE)


