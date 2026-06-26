#install.packages(c("car", "sf"))
library(tidyverse)
library(here)
library(ggplot2)
library(dplyr)
library(car)
library(sf)           

#load cleaned data 
df_raw <- read.csv(here('data/england_data.csv'))

#Summarise data by local authority
df <- df_raw %>%
  group_by(ladcode20, laname) %>%
  summarise(
    population_2020 = sum(population_2020, na.rm = TRUE),
    population_2015 = sum(population_2015, na.rm = TRUE),
    births_2020 = sum(births_2020, na.rm = TRUE),
    internal_net_2020 = sum(internal_net_2020, na.rm = TRUE),
    international_net_2020 = sum(international_net_2020, na.rm = TRUE),
    cumulative_net_migration_15_20 = sum(cumulative_net_migration_15_20, na.rm = TRUE),
    .groups = "drop"
  )

# Pearson correlation matrix 
cor_matrix <- cor(
  df[, c('population_2020', 'population_2015', 'births_2020', 'internal_net_2020', 'international_net_2020', 'cumulative_net_migration_15_20')], 
  use = "complete.obs"
)
print(cor_matrix)

# simple linear regression (population_2020 ~ births_2020)
model_births_pop <- lm(population_2020 ~ births_2020, data = df)
print(summary(model_births_pop))

# predict the most service-stressed local authorities based just on birth data
df %>%
  mutate(
    predicted_simple = predict(model_births_pop),
    residual_simple  = resid(model_births_pop)
  ) %>%
  arrange(desc(residual_simple)) %>%
  select(laname, population_2020, births_2020, predicted_simple, residual_simple) %>%
  head(5)

# multiple linear regression (adds migration and 2015 baseline)
model_multiple <- lm(
  population_2020 ~ births_2020 + internal_net_2020 + international_net_2020 + cumulative_net_migration_15_20 + population_2015, 
  data = df
)
print(summary(model_multiple))

# Calculate the IQR of the residuals for the simple and multiple models to compare the reduction in programmatic error
iqr_simple   <- IQR(resid(model_births_pop))
iqr_multiple <- IQR(resid(model_multiple))
pct_reduction <- (iqr_simple - iqr_multiple) / iqr_simple * 100

#print the results
print(paste("Simple Model Residual IQR:", round(iqr_simple, 2)))
print(paste("Multiple Model Residual IQR:", round(iqr_multiple, 2)))
print(paste("Programmatic Error Reduction:", round(pct_reduction, 2), "%"))

# nested model comparison — does the multiple model improve on births-only?
print(anova(model_births_pop, model_multiple))

#check for multicollinearity using VIF
print(vif(model_multiple))

#Making predictions using the multiple model
df$predicted_population <- predict(model_multiple, newdata = df)
df$residuals_population <- resid(model_multiple)

#Identify the most service-stressed local authorities (Positive Residuals - Unexplained Demand)
most_stressed <- df %>% 
    select(laname, population_2020, predicted_population, residuals_population) %>%
    arrange(desc(residuals_population)) %>%
    head(5)
print(most_stressed)

# Identify the least service-stressed local authorities (Negative Residuals - Capacity Surplus)
least_stressed <- df %>% 
    select(laname, population_2020, predicted_population, residuals_population) %>%
    arrange(desc(residuals_population)) %>%
    tail(5)
print(least_stressed)


#Residuals vs Fitted values plot 
residuals_plot <- ggplot(df, aes(x = predicted_population, y = residuals_population)) +
  geom_point(color = "purple") +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red") +
  labs(title = "Residuals vs Fitted Values", x = "Fitted Values (Predicted Population)", y = "Residuals") +
  theme_minimal()

print(residuals_plot)

ggsave(here('outputs/03_england_residual_plot.png'), plot = residuals_plot, width = 8, height = 5)


#AI guidance was required when creating the geospatial mapping
#Geospatial mapping of service stress
shapefile <- st_read(here('data', 'LAD_DEC_2020_UK_BGC.shp'))

map_data <- shapefile %>%
  inner_join(df, by = c("LAD20CD" = "ladcode20")) %>%
  st_transform(crs = 4326)

#static heatmap
static_heatmap <- ggplot(map_data) +
  geom_sf(aes(fill = residuals_population), color = NA) +
  scale_fill_gradient2(low = "blue", mid = "white", high = "red", midpoint = 0) +
  labs(
    title = "Service Stress Heatmap", 
    subtitle = "Visualising Regression Residuals by Local Authority",
    caption = "Based on ONS 2020 Data and Linear Regression Model",
    fill = "Residuals") +
  theme_minimal()

print(static_heatmap)

ggsave(here('outputs/03_england_heatmap.png'), plot = static_heatmap, width = 8, height = 5)






