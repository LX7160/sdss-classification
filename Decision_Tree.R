# Decision tree
# Packages
library(tidyverse)
library(tidymodels)
library(rpart)

tidymodels_prefer()
set.seed(131)

# Modeling setup
setup <- readRDS('/Users/yuling/model_results/model_setup.rds')

stars_folds <- setup$folds
recipe_full <- setup$recipe_full
recipe_no_redshift <- setup$recipe_no_redshift
stars_metrics <- metric_set(accuracy, roc_auc)

# Model specification
tree_model <- decision_tree(cost_complexity = tune(), tree_depth = tune(), min_n = tune()) %>%
  set_engine('rpart') %>%
  set_mode('classification')

# Tuning grid
tree_grid <- expand_grid(
  cost_complexity = c(0.00001, 0.0001, 0.001, 0.01),
  tree_depth = c(5, 10, 20),
  min_n = c(5, 20)
)

# Workflows
tree_full_wf <- workflow() %>%
  add_model(tree_model) %>%
  add_recipe(recipe_full)

tree_no_redshift_wf <- workflow() %>%
  add_model(tree_model) %>%
  add_recipe(recipe_no_redshift)

# Hyperparameter tuning: with redshift
set.seed(131)

tree_full_time <- system.time({
  tree_full_tune <- tree_full_wf %>%
    tune_grid(
      resamples = stars_folds, grid = tree_grid,
      metrics = stars_metrics, control = control_grid(verbose = TRUE)
    )
})

print(tree_full_time)
saveRDS(tree_full_tune, 'model_results/tree_full_tune.rds')

# Hyperparameter tuning: without redshift
set.seed(131)

tree_no_redshift_time <- system.time({
  tree_no_redshift_tune <- tree_no_redshift_wf %>%
    tune_grid(
      resamples = stars_folds, grid = tree_grid,
      metrics = stars_metrics, control = control_grid(verbose = TRUE)
    )
})

print(tree_no_redshift_time)
saveRDS(tree_no_redshift_tune, 'model_results/tree_no_redshift_tune.rds')

# Summarise runtime
tree_runtime <- tibble(
  Model = 'Decision Tree',
  Predictor_Set = c('With redshift', 'Without redshift'),
  Seconds = c(tree_full_time['elapsed'], tree_no_redshift_time['elapsed'])
) %>%
  mutate(Minutes = Seconds / 60)

print(tree_runtime)
saveRDS(tree_runtime, 'model_results/tree_runtime.rds')

# Check tuning results
show_best(tree_full_tune, metric = 'accuracy')
show_best(tree_no_redshift_tune, metric = 'accuracy')

# Visualize tuning results
autoplot(tree_full_tune)
autoplot(tree_no_redshift_tune)
