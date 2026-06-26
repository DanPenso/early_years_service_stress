#install.packages(c("caret", "pROC", "gridExtra", "grid", "dplyr"))

library(tidyverse)
library(caret)
library(pROC)
library(here)
library(class)
library(rpart)
library(gridExtra)
library(grid)
library(dplyr)


df_raw <- read.csv(here('data', 'england_data.csv'))
df <- df_raw 

# Refit multiple regression to use the stress residuals for classification
model_full <- lm(
  population_2020 ~ births_2020 + internal_net_2020 + international_net_2020 + cumulative_net_migration_15_20 + population_2015, 
  data = df
)
df$residuals_population <- resid(model_full)

# Set 'stressed' defined as the top 25% of residuals
threshold <- quantile(df$residuals_population, 0.75)
df$is_stressed <- factor(ifelse(df$residuals_population > threshold, "Yes", "No"), levels = c("No", "Yes"))

#Train/Test Split
set.seed(123)
train_index <- createDataPartition(df$is_stressed, p = 0.8, list = FALSE)
train_data  <- df[train_index, ]
test_data   <- df[-train_index, ]

fit_control <- trainControl(method = 'none', classProbs = TRUE)

#Logistic Regression
log_model <- train(
  is_stressed ~ births_2020 + internal_net_2020 + international_net_2020 + cumulative_net_migration_15_20,
  data = train_data,
  method = "glm",
  family = "binomial",
  trControl = fit_control
)

log_prob <- predict(log_model, newdata = test_data, type = "prob")[,"Yes"]
log_pred <- predict(log_model, newdata = test_data)

# Decision Tree
tree_model <- rpart(
  is_stressed ~ births_2020 + internal_net_2020 + international_net_2020 + cumulative_net_migration_15_20, 
  data = train_data, 
  method = "class"
)

tree_pred  <- predict(tree_model, newdata = test_data, type = "class")
tree_prob  <- predict(tree_model, newdata = test_data, type = "prob")[,2]

# KNN 
knn_model <- train(
  is_stressed ~ births_2020 + internal_net_2020 + international_net_2020 + cumulative_net_migration_15_20,
  data = train_data, 
  method = "knn", 
  trControl = fit_control,
  preProcess = c("center", "scale"), 
  tuneGrid = data.frame(k = 3)      
)

knn_prob <- predict(knn_model, newdata = test_data, type = "prob")[,"Yes"]
knn_pred <- predict(knn_model, newdata = test_data)

# ROC Curves & AUC
roc_log  <- roc(response = test_data$is_stressed, predictor = log_prob, levels = c("No", "Yes"), quiet = TRUE)
roc_tree <- roc(response = test_data$is_stressed, predictor = tree_prob, levels = c("No", "Yes"), quiet = TRUE)
roc_knn  <- roc(test_data$is_stressed, knn_prob, levels = c("No", "Yes"), quiet = TRUE)

roc_plot <- ggroc(
  list(
    "Logistic Regression" = roc_log,
    "Decision Tree" = roc_tree,
    "KNN (k=3)" = roc_knn
  ),
  legacy.axes = TRUE,
  linewidth = 1.2
) +
  scale_color_manual(values = c("blue", "darkgreen", "red")) +
  labs(
    title = "ROC Comparison (England)",
    x = "False Positive Rate",
    y = "True Positive Rate",
    color = "Model"
  ) +
  theme_minimal()
print(roc_plot)

# Save the ROC plot
ggsave(
  here("outputs", "06_england_roc_comparison.png"),
  plot = roc_plot,
  width = 8,
  height = 5
)

print(paste("AUC Logit:", auc(roc_log)))
print(paste("AUC Tree:", auc(roc_tree)))


# Comparison Table
model_results <- data.frame(
  Model = c("Logistic Regression", "Decision Tree", "KNN (k=3)"),
  Accuracy = c(
    mean(log_pred == test_data$is_stressed),
    mean(tree_pred == test_data$is_stressed),
    mean(knn_pred == test_data$is_stressed)
  )
)
print(model_results)

# Accuracy Comparison
accuracy_plot <- ggplot(model_results, aes(x = Model, y = Accuracy, fill = Model)) +
  geom_col(color = "black", width = 0.6, alpha = 0.8) +
  theme_minimal() +
  scale_fill_brewer(palette = "Set1") +
  labs(title = "Model Accuracy Comparison", y = "Accuracy", x = "Algorithm") +
  ylim(0, 1) +
  theme(legend.position = "none")

print(accuracy_plot)
ggsave(here('outputs', '06_england_accuracy_comparison.png'), plot = accuracy_plot, width = 8, height = 5)

#build confusion matrixes for each model for explainability
cm_log  <- confusionMatrix(log_pred,  test_data$is_stressed, positive = "Yes")
cm_tree <- confusionMatrix(tree_pred, test_data$is_stressed, positive = "Yes")
cm_knn  <- confusionMatrix(knn_pred,  test_data$is_stressed, positive = "Yes")

extract_counts <- function(cm, model_name) {
  tab <- cm$table
   data.frame(
    Model = model_name,
    TP = tab["Yes", "Yes"],
    FP = tab["Yes", "No"],
    TN = tab["No", "No"],
    FN = tab["No", "Yes"]
  )
}

cm_table <- bind_rows(
  extract_counts(cm_log,  "Logistic Regression"),
  extract_counts(cm_tree, "Decision Tree"),
  extract_counts(cm_knn,  "KNN (k=3)")
)

tbl <- tableGrob(cm_table, rows = NULL)

png(
  filename = here("outputs", "06_england_confusion_matrix_table.png"),
  width = 8,
  height = 4,
  units = "in",
  res = 150
)
grid.newpage()
grid.draw(tbl)
dev.off()

