# Random forest

# Packages
library(tidyverse)
library(tidymodels)
library(ranger)

tidymodels_prefer()
set.seed(131)

# Modeling setup
setup <- readRDS('/Users/yuling/model_results/model_setup.rds')

stars_folds <- setup$folds
recipe_full <- setup$recipe_full
recipe_no_redshift <- setup$recipe_no_redshift
stars_metrics <- metric_set(accuracy, roc_auc)

# Model specification
rf_model <- rand_forest(mtry = tune(), trees = 200, min_n = tune()) %>%
  set_engine('ranger', importance = 'impurity', num.threads = 4) %>%
  set_mode('classification')

# Tuning grid
rf_grid <- expand_grid(
  mtry = c(2, 4, 7),
  min_n = c(5, 15, 30)
)

# Workflows
rf_full_wf <- workflow() %>%
  add_model(rf_model) %>%
  add_recipe(recipe_full)

rf_no_redshift_wf <- workflow() %>%
  add_model(rf_model) %>%
  add_recipe(recipe_no_redshift)

# Hyperparameter tuning: with redshift
set.seed(131)

rf_full_time <- system.time({
  rf_full_tune <- rf_full_wf %>%
    tune_grid(
      resamples = stars_folds, grid = rf_grid,
      metrics = stars_metrics, control = control_grid(verbose = TRUE)
    )
})

print(rf_full_time)
saveRDS(rf_full_tune, 'model_results/rf_full_tune.rds')

# Hyperparameter tuning: without redshift
set.seed(131)

rf_no_redshift_time <- system.time({
  rf_no_redshift_tune <- rf_no_redshift_wf %>%
    tune_grid(
      resamples = stars_folds, grid = rf_grid,
      metrics = stars_metrics, control = control_grid(verbose = TRUE)
    )
})

print(rf_no_redshift_time)
saveRDS(rf_no_redshift_tune, 'model_results/rf_no_redshift_tune.rds')

# Summarise runtime
rf_runtime <- tibble(
  Model = 'Random Forest',
  Predictor_Set = c('With redshift', 'Without redshift'),
  Seconds = c(rf_full_time['elapsed'], rf_no_redshift_time['elapsed'])
) %>%
  mutate(Minutes = Seconds / 60)

print(rf_runtime)
saveRDS(rf_runtime, 'model_results/rf_runtime.rds')

# Check tuning results
show_best(rf_full_tune, metric = 'accuracy')
show_best(rf_no_redshift_tune, metric = 'accuracy')

# Visualise tuning results
autoplot(rf_full_tune)
autoplot(rf_no_redshift_tune)
