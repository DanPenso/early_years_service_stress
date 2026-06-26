#K-Means Clustering
library(cluster)
library(tidyverse)
library(ggplot2)
library(here)
library(dplyr)
library(scales)

df_raw <- read.csv(here('data/england_data.csv'))

df <- df_raw %>%
  group_by(laname) %>%
  summarise(
    births_2020 = sum(births_2020, na.rm = TRUE), 
    total_net_migration_2020 = sum(total_net_migration_2020, na.rm = TRUE) # Swapped to File 3 Variable
  )

#prepare for clustering by selecting relevant features and scaling the data
cluster_data <- df %>%
  select(laname, births_2020, total_net_migration_2020) %>%
  drop_na()

cluster_data_scaled <- scale(cluster_data[,c('births_2020', 'total_net_migration_2020')])

#Determine the optimal number of clusters using the Elbow method
wss <- sapply(1:10, function(k) {
  kmeans(cluster_data_scaled, centers = k, nstart = 25)$tot.withinss
})

elbow_df <- data.frame(k = 1:10, wss = wss)

elbow_plot <- ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line() +
  geom_point() +
  labs(title = "Elbow Method for K-Means Clusters", x = "Number of Clusters (k)", y = "Total") +
  theme_minimal()
print(elbow_plot)

ggsave(here('outputs/04a_elbow_plot.png'), plot = elbow_plot)


#create silhouette to evaluate cluster quality
silhouette_scores <- sapply(2:10, function(k) {
  km <- kmeans(cluster_data_scaled, centers = k, nstart = 25)
  mean(silhouette(km$cluster, dist(cluster_data_scaled))[, 3])
})

silhouette_df <- data.frame(k = 2:10, silhouette_score = silhouette_scores)

silhouette_plot <- ggplot(silhouette_df, aes(x = k, y = silhouette_score)) +
  geom_line() +
  geom_point() +
  labs(title = "Silhouette Scores for Different Numbers of Clusters", x = "Number of Clusters (k)", y = "Average Silhouette Score") +
  theme_minimal()

print(silhouette_plot)
ggsave(here('outputs/04b_silhouette_plot.png'), plot = silhouette_plot)

#Perform K-Means clustering with 4 clusters after observing elbow and silhouette plots
set.seed(123)
k <- 4
kmeans_result <- kmeans(cluster_data_scaled, centers = k, nstart = 25)

cluster_data$cluster <- as.factor(kmeans_result$cluster)
cluster_plot <- ggplot(cluster_data, aes(
    x = births_2020, 
    y = total_net_migration_2020, 
    fill = as.factor(cluster) 
  )) +

  # Draw the points
  geom_point(shape = 21, size = 4.5, color = "black", stroke = 0.8, alpha = 0.85) +
  labs(
    title = "K-Means Clustering of Local Authorities (England)", 
    x = "Births in 2020", 
    y = "Total Net Migration (2020)",
    fill = "Demographic Cluster" 
  ) +
  theme_minimal() +
  scale_fill_brewer(palette = "Set1") 

print(cluster_plot)
ggsave(here('outputs/04_england_clusters.png'), plot = cluster_plot, width = 10, height = 7)


# Summarise each k-means cluster in table: size, mean/median births and migration
cluster_profile <- cluster_data %>%
  group_by(cluster) %>%
  summarise(
    n_local_authorities = n(),
    mean_births_2020 = mean(births_2020, na.rm = TRUE),
    median_births_2020 = median(births_2020, na.rm = TRUE),
    mean_net_migration = mean(total_net_migration_2020, na.rm = TRUE),
    median_net_migration = median(total_net_migration_2020, na.rm = TRUE)
  ) %>%
  mutate(
    pct_of_total = percent(n_local_authorities / sum(n_local_authorities), accuracy = 0.1)
  ) %>%
  arrange(cluster)

print(cluster_profile)
write.csv(cluster_profile, here("outputs", "04_england_cluster_profile.csv"), row.names = FALSE)

