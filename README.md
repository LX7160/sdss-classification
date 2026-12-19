# Project overview

This project compares four classification methods for classifying objects observed in the sky into stars, galaxies, and quasars using the SDSS17 dataset. Changes in model performance with and without redshift as a predictor are evaluated.

# Report

Read:
Download [SDSS17_Final_Project.html](./SDSS17_Final_Project.html) and open it in your browser. The [codebook](./codebook.html) describes the variables in [star_classification.csv](./star_classification.csv).

Render:
Run Quarto render [SDSS17_Final_Project.qmd](./SDSS17_Final_Project.qmd) after downloading R, Quarto, and the R packages listed in the QMD source.

To rerun the model tuning, update the readRDS() path in Decision_Tree.R and Random_Forest.R to model_results/model_setup.rds, then run the scripts.

# Data and Image credits

The report includes references for the SDSS17 dataset and the images used in the introduction.
