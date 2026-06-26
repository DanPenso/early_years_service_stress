library(tidyverse)
library(here)
library(ggplot2)
library(dplyr)

# Hypothesis testing :
#   Research Hypothesis 1 — high vs low birth-rate groups differ in population_2020

#load and aggregate data
df_raw <- read.csv(here('data', 'england_data.csv'))

df <- df_raw %>%
  group_by(laname) %>%
  summarise(
    population_2020 = sum(population_2020), 
    births_2020 = sum(births_2020), 
    internal_net_2020 = sum(internal_net_2020),
    .groups = 'drop'
  )

#define the grouping variables
median_births <- median(df$births_2020)
df <- df %>%
  mutate(birth_category = ifelse(births_2020 > median_births, "High Birth Rate", "Low Birth Rate"))

#Exploratory visualisation - Boxplot
boxplot_plot <- ggplot(df, aes(x = birth_category, y = population_2020, fill = birth_category)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Population Comparison: High vs Low Birth Rate Groups",
       x = "Council Category", y = "Total Early-Years Population")
print(boxplot_plot)

ggsave(
  here('outputs', '05_england_hypothesis_boxplot.png'), 
  plot = boxplot_plot, 
  width = 8, 
  height = 5
)


# Assumption check : normality of population within each birth group
# H0: population is normally distributed in the group
# H1: population is not normally distributed in the group
shapiro_high <- shapiro.test(df$population_2020[df$birth_category == "High Birth Rate"])
shapiro_low <- shapiro.test(df$population_2020[df$birth_category == "Low Birth Rate"])

print(shapiro_high)
print(shapiro_low)

# Normal Q-Q plots of population_2020 within each birth_category
qq_plot <- ggplot(df, aes(sample = population_2020)) +
  stat_qq(alpha = 0.7) +
  stat_qq_line(color = "red", linewidth = 0.8) +
  facet_wrap(~ birth_category, scales = "free") +
  theme_minimal() +
  labs(
    title = "Q-Q plots: early-years population by LA birth-rate group",
    x = "Expected normal distribution",
    y = "model residuals"
  )

print(qq_plot)
ggsave(
  here("outputs", "05_england_hypothesis_qq_population.png"),
  plot = qq_plot,
  width = 9,
  height = 4.5
)

#wilcoxon test used because the population is not normally distributed

# Research Hypothesis 1: distribution of population_2020 differs between birth-rate groups
# H0: no difference in population distribution (high vs low birth rate)
# H1: distributions differ 
result <- wilcox.test(population_2020 ~ birth_category, data = df)

print(result)

group_medians <- df %>%
  group_by(birth_category) %>%
  summarise(
    n = n(),
    median_pop_2020 = median(population_2020, na.rm = TRUE),
    iqr_pop_2020 = IQR(population_2020, na.rm = TRUE)
  )
print(group_medians)




