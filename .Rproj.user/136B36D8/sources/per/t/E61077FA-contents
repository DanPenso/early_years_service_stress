#Understand the distribution of early years population and identify regional trends
#install.packages("psych")
library(tidyverse)
library(ggplot2)
library(psych)
library(here)

# load cleaned data — one row per local authority (matches clustering / modelling scripts)
df_raw <- read.csv(here('data/england_data.csv'))

df <- df_raw

#Descriptive statistics
cols_to_describe <- c(
  'population_2020', 
  'population_2015', 
  'births_2020', 
  'internal_net_2020', 
  'international_net_2020',
  'cumulative_net_migration_15_20'
)
print(describe(df[, cols_to_describe]))

# Temporal trend: change in 0-5 population (2015 vs 2020)
df <- df %>%
  mutate(pop_change = population_2020 - population_2015)

# How many councils grew vs shrank?
df %>%
  count(direction = case_when(
    pop_change > 0 ~ "grew",
    pop_change < 0 ~ "shrank",
    TRUE ~ "unchanged"
  ))

# Largest increases and decreases
df %>%
  arrange(desc(pop_change)) %>%
  select(laname, population_2015, population_2020, pop_change) %>%
  head(10)

df %>%
  arrange(pop_change) %>%
  select(laname, population_2015, population_2020, pop_change) %>%
  head(10)

table(ifelse(df$pop_change > 0, "grew", "shrank"))

#Histogram of population distribution checking for skewness
histogram_plot <- ggplot(df, aes(x = population_2020)) +
  geom_histogram(binwidth = 1000, fill = "royalblue", color = "black", alpha = 0.8) +
  labs(
    title = "Distribution of Population Aged 0-5 in English Local Authorities", 
    x = "Early Years Population Size (2020)", 
    y = "Frequency (Count of LAs)"
  ) +
  theme_minimal()

print(histogram_plot)

ggsave(
  here('outputs', '02_population_distribution_histogram.png'), 
  plot = histogram_plot, 
  width = 8, 
  height = 5
)

# Boxplot: distribution of births in 2020 across all English local authorities
births_boxplot <- ggplot(df, aes(x = "All LAs", y = births_2020)) +
  geom_boxplot(fill = "steelblue", alpha = 0.75, width = 0.35, outlier.alpha = 0.5) +
  geom_jitter(width = 0.08, alpha = 0.25, size = 1.2) +
  theme_minimal() +
  labs(
    title = "Distribution of births (2020) across English local authorities",
    x = NULL,
    y = "Births in 2020"
  )

print(births_boxplot)

ggsave(
  here("outputs", "02_england_births_2020_boxplot.png"),
  plot = births_boxplot,
  width = 8,
  height = 5
)

#violin plot to show the distribution of population size by local authority
# Benchmark cover 8 local authorities to display a range of real locations in relation to the national distribution
focus_las <- c(
  "Birmingham", "Buckinghamshire", "Bristol, City of", "Wiltshire", 
  "Isle of Wight", "Hartlepool", "Rutland", "City of London"     
)

# Filter the highlights
df_highlights <- df %>% filter(laname %in% focus_las)

# Generate the Vertical Profile Violin
# jitter points used to show the density clearly
# nudge function used to avoid overlap with jitter points
benchmark_violin <- ggplot(df, aes(x = "England", y = population_2020)) +
    geom_violin(fill = "royalblue", alpha = 0.2, color = "grey60", trim = FALSE) +
    geom_jitter(width = 0.05, alpha = 0.1, color = "grey40") +
    geom_point(data = df_highlights, aes(color = laname), size = 4, shape = 18) +
    geom_text(data = df_highlights, aes(label = laname), 
            hjust = -0.2, nudge_x = 0.05, fontface = "bold", size = 3.5) +
  labs(
    title = "Population Distribution by Local Authority - 2020",
    subtitle = "Benchmarking 8 Local Authorities to display national distribution",
    x = NULL,
    y = "Early Years Population Size (0-5)",
      ) +
  theme_minimal() +
  scale_color_brewer(palette = "Paired") +
  theme(
    legend.position = "none",
    axis.text.x = element_text(face = "bold", size = 12)
  )

print(benchmark_violin)
#note - view in outputs as viewing in RStudio is a bit squished

# Save output plot
ggsave(here('outputs', '02_eda_population_benchmark_display_violin.png'), plot = benchmark_violin, width = 8, height = 12)


# Scatter plot to show the relationship between population size and births in 2020
scatter_plot <- ggplot(df, aes(x = population_2020, y = births_2020)) +
  geom_point(color = "darkred", size = 2.5, alpha = 0.8) +
  geom_smooth(method = "lm", color = "black", linetype = "dashed", se = FALSE) + 
  labs( 
    title = "Births vs Population Size in English Local Authorities (2020)", 
    x = "Early Years Population Size", 
    y = "Number of Births"
  ) +
  theme_minimal()

print(scatter_plot)

# Save the plot
ggsave(
  here('outputs', '02_England_births_vs_population.png'), 
  plot = scatter_plot, 
  width = 8, 
  height = 5
)

