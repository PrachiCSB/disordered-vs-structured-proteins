# Disorder prediction from sequence and structure features

This repository has the machine-learning part of the analysis: a notebook that trains classifiers to separate disordered from structured proteins

The data set has disordered (Class 1) and structured (Class 0) proteins. Each protein is described by three feature sets:

- **Sequence** (12 features): molecular weight, isoelectric point, instability index, GRAVY, aromaticity, disorder and order fractions, and the fractions of polar uncharged, negatively charged, positively charged, non-polar and aromatic residues.
- **Structure** (8 features): SASA, radius of gyration, total atoms, packing density, number of cavities, and the number of residues within 30 Å, 30-60 Å and above 60 Å from the Centroid of the structures.
- **Combined**: the sequence and structure features are considered together.

Four classifiers are trained on each set: random forest, logistic regression, SVM and XGBoost.

## Contents

```text
.
├── data/
│   ├── protein_sequence_data.xlsx
│   └── protein_structure_data.xlsx
├── model-pipeline.ipynb
├── significance-testing.py
├── requirements.txt
├── README.md
└── WORKFLOW.md
```

`metrics/`, `plots/` and `train-test-splits/` are not included. The notebook creates them when it runs.

## Setup

```bash
python -m venv .venv
.venv\Scripts\activate        # Linux/macOS: source .venv/bin/activate
pip install -r requirements.txt
```

## Running

Open `model-pipeline.ipynb` and run it from top to bottom. It does the following:

1. Loads the two Excel files in `data/`, keeps one entry per protein and keeps only the proteins present in both files.
2. Makes one 80/20 train/test split on protein IDs (random seed 42) and uses it for all three feature sets. The split is saved in `train-test-splits/`.
3. For each classifier and feature set, picks hyperparameters with a 5-fold stratified grid search (balanced accuracy) on the training set, then evaluates once on the test set.
4. Saves the metrics, predictions, feature importances (including permutation importance and SHAP), trained models and plots to `metrics/` and `plots/`.
5. Compares the models and feature sets with summary tables and plots in `plots/comparison/`.

Class imbalance is handled with `class_weight="balanced"` for random forest, logistic regression and SVM, and with `scale_pos_weight` for XGBoost.

See WORKFLOW.md for the input files, the output folders and the order of the steps in more detail.

## Notes

- The two Excel files are the only input the notebook needs.
- Results are not included, so the notebook has to be run once to produce them.
