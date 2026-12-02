# Workflow

How to run the classification and what ends up where. Run everything from the repository's main directory, because the notebook and the script use relative paths.

## 1. Input

The notebook reads two files from `data/`:

```text
data/
├── protein_sequence_data.xlsx
└── protein_structure_data.xlsx
```

Both have one row per protein, a `Protein` column (UniProt ID) and a `Class` column (1 = disordered, 0 = structured).

## 2. Notebook: `model-pipeline.ipynb`

Open the notebook and run the cells in order. The first group of cells only defines functions (shared evaluation code and one pipeline each for random forest, logistic regression, SVM and XGBoost, plus the comparison plots). Nothing is trained until the cells that call them.

| Part | What it does | Output |

| Data loading and checks | Reads the two Excel files, compares protein IDs and counts missing values | printed in the notebook |
| Train/test split | Keeps one row per protein, keeps proteins present in both files, splits 80/20 by protein ID (seed 42) | `train-test-splits/` |
| PCA | PCA of the structure features (explained variance and loadings) | printed in the notebook |
| Model runs | Trains each of the four classifiers on the sequence, structure and combined features | `metrics/<model>/`, `plots/<model>/` |
| Correlation | Correlation matrix of all sequence and structure features | `metrics/corr.csv` |
| Model comparison | Compares the four models and three feature sets | `plots/model_comparison/`, `plots/comparison/`, `metrics/comparison/` |

Each model is tuned with a 5-fold stratified grid search on the training set (balanced accuracy). The test set is only used once, for the final evaluation.

### Output folders

`<model>` is `rf`, `lr`, `svm` or `xgb`, and `<dataset>` is `sequence`, `structure` or `combined`.

```text
train-test-splits/
├── seq_train.csv, seq_test.csv
├── str_train.csv, str_test.csv
└── combined_train.csv, combined_test.csv

metrics/
├── corr.csv
├── <model>/
│   ├── <dataset>_metrics.csv
│   ├── <dataset>_best_params.json
│   ├── <dataset>_cv_scores.csv
│   ├── <dataset>_grid_results.csv
│   ├── <dataset>_confusion_matrix.csv
│   ├── <dataset>_classification_report.csv
│   ├── <dataset>_predictions.csv
│   ├── <dataset>_roc_curve.csv, <dataset>_pr_curve.csv
│   ├── <dataset>_permutation_importance.csv
│   ├── <dataset>_shap_importance.csv
│   ├── <dataset>_model.pkl
│   └── feature importance table (coefficients, impurity importance or gain, depending on the model)
└── comparison/
    ├── master_metrics.csv, ranking_summary.csv, model_win_tally.csv
    └── agreement/

plots/
├── <model>/            confusion matrix, ROC, PR, feature importance, permutation importance,
│                       SHAP and probability distribution plots for each dataset
├── model_comparison/
└── comparison/         by_dataset, by_model, ROC and PR overlays, heatmaps, agreement
```

The SVM and XGBoost folders contain one extra file each (`<dataset>_svm_diagnostics.csv` and `<dataset>_xgb_importance_types.csv`).