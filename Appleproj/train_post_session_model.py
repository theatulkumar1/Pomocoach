#!/usr/bin/env python3
"""
train_post_session_model.py

Production-ready training script for "Post-session completion" model (Model 2).

Requirements:
- pandas
- scikit-learn
- joblib
"""

import os
import logging
from typing import List, Tuple

import pandas as pd
from sklearn.preprocessing import LabelEncoder
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn import metrics
import joblib

# -------------------------
# Configuration
# -------------------------
CSV_PATH = "post_sessions.csv"
MODEL_DIR = "model"
MODEL_PATH = os.path.join(MODEL_DIR, "session_completion_model.pkl")
ENCODER_PATH = os.path.join(MODEL_DIR, "task_encoder_model2.pkl")
FEATURE_ORDER_PATH = os.path.join(MODEL_DIR, "feature_order_model2.pkl")

RANDOM_STATE = 42
TEST_SIZE = 0.20
RANDOM_FOREST_PARAMS = {
    "n_estimators": 200,
    "random_state": RANDOM_STATE,
    "class_weight": "balanced",
    "n_jobs": -1,
}

# Features requested by the prompt
FEATURE_ORDER = [
    "time_of_day",
    "task_type",
    "planned_minutes",
    "actual_minutes",
    "breaks_taken",
    "distraction_count",
    "energy_level",
]

TARGET_COLUMN = "session_completed"

# Important columns that must not be missing
IMPORTANT_COLUMNS = FEATURE_ORDER + [TARGET_COLUMN]

# -------------------------
# Logging
# -------------------------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger(__name__)


# -------------------------
# Functions
# -------------------------
def ensure_model_dir(path: str) -> None:
    if not os.path.exists(path):
        os.makedirs(path, exist_ok=True)
        logger.info("Created model directory at %s", path)
    else:
        logger.info("Model directory already exists at %s", path)


def load_dataset(csv_path: str) -> pd.DataFrame:
    logger.info("Loading dataset from %s", csv_path)
    df = pd.read_csv(csv_path)
    return df


def inspect_and_clean(df: pd.DataFrame) -> pd.DataFrame:
    # Display the first 5 rows (for debug/visibility when script runs)
    logger.info("First 5 rows of the dataset:")
    logger.info("\n%s", df.head(5).to_string(index=False))

    # Check missing values
    missing_summary = df[IMPORTANT_COLUMNS].isnull().sum()
    logger.info("Missing values per important column:\n%s", missing_summary.to_string())

    # Drop rows missing any important column
    before = len(df)
    df_clean = df.dropna(subset=IMPORTANT_COLUMNS).reset_index(drop=True)
    after = len(df_clean)
    logger.info("Dropped %d rows with missing important columns (from %d to %d rows).", before - after, before, after)

    # Optional: cast types (attempt safe casts)
    try:
        df_clean["time_of_day"] = df_clean["time_of_day"].astype(int)
        df_clean["planned_minutes"] = df_clean["planned_minutes"].astype(int)
        df_clean["actual_minutes"] = df_clean["actual_minutes"].astype(int)
        df_clean["breaks_taken"] = df_clean["breaks_taken"].astype(int)
        df_clean["distraction_count"] = df_clean["distraction_count"].astype(int)
        df_clean["energy_level"] = df_clean["energy_level"].astype(int)
        df_clean[TARGET_COLUMN] = df_clean[TARGET_COLUMN].astype(int)
    except Exception as e:
        logger.warning("Type cast warning: %s", e)

    return df_clean


def encode_task_type(df: pd.DataFrame, encoder: LabelEncoder = None) -> Tuple[pd.DataFrame, LabelEncoder]:
    if encoder is None:
        encoder = LabelEncoder()
        df["task_type_encoded"] = encoder.fit_transform(df["task_type"].astype(str))
        logger.info("Fitted LabelEncoder for task_type with classes: %s", encoder.classes_.tolist())
    else:
        df["task_type_encoded"] = encoder.transform(df["task_type"].astype(str))
        logger.info("Transformed task_type using provided encoder.")

    return df, encoder


def prepare_features(df: pd.DataFrame) -> Tuple[pd.DataFrame, pd.Series, List[str]]:
    # encode task_type
    df, encoder = encode_task_type(df)

    # build final feature dataframe in requested order,
    # replacing task_type with task_type_encoded
    final_features = []
    for feat in FEATURE_ORDER:
        if feat == "task_type":
            final_features.append("task_type_encoded")
        else:
            final_features.append(feat)

    X = df[final_features].copy()
    y = df[TARGET_COLUMN].copy()

    logger.info("Feature columns used: %s", final_features)
    logger.info("Target distribution:\n%s", y.value_counts().to_string())

    return X, y, encoder, final_features


def split_data(X: pd.DataFrame, y: pd.Series) -> Tuple:
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=TEST_SIZE, random_state=RANDOM_STATE, stratify=y
    )
    logger.info("Split data: train=%d, test=%d", len(X_train), len(X_test))
    return X_train, X_test, y_train, y_test


def train_model(X_train: pd.DataFrame, y_train: pd.Series):
    clf = RandomForestClassifier(**RANDOM_FOREST_PARAMS)
    logger.info("Training RandomForestClassifier with params: %s", RANDOM_FOREST_PARAMS)
    clf.fit(X_train, y_train)
    logger.info("Model training complete.")
    return clf


def evaluate_model(clf, X_test: pd.DataFrame, y_test: pd.Series) -> None:
    logger.info("Evaluating model on test set...")
    y_pred = clf.predict(X_test)

    accuracy = metrics.accuracy_score(y_test, y_pred)
    precision = metrics.precision_score(y_test, y_pred, zero_division=0)
    recall = metrics.recall_score(y_test, y_pred, zero_division=0)
    f1 = metrics.f1_score(y_test, y_pred, zero_division=0)
    cm = metrics.confusion_matrix(y_test, y_pred)

    logger.info("Accuracy: %.4f", accuracy)
    logger.info("Precision: %.4f", precision)
    logger.info("Recall: %.4f", recall)
    logger.info("F1-score: %.4f", f1)
    logger.info("Confusion Matrix:\n%s", cm)

    # Also print a classification report for more detail
    report = metrics.classification_report(y_test, y_pred, zero_division=0)
    logger.info("Classification Report:\n%s", report)

    # For visibility to user, print the key metrics to stdout
    print(f"Accuracy: {accuracy:.4f}")
    print(f"Precision: {precision:.4f}")
    print(f"Recall: {recall:.4f}")
    print(f"F1-score: {f1:.4f}")
    print("Confusion Matrix:")
    print(cm)


def save_artifacts(clf, encoder: LabelEncoder, feature_order: List[str]) -> None:
    logger.info("Saving artifacts to %s", MODEL_DIR)
    joblib.dump(clf, MODEL_PATH)
    logger.info("Saved model to %s", MODEL_PATH)

    joblib.dump(encoder, ENCODER_PATH)
    logger.info("Saved LabelEncoder to %s", ENCODER_PATH)

    joblib.dump(feature_order, FEATURE_ORDER_PATH)
    logger.info("Saved feature order to %s", FEATURE_ORDER_PATH)


def main(csv_path: str = CSV_PATH) -> None:
    ensure_model_dir(MODEL_DIR)

    # Step 1 - Load dataset
    df = load_dataset(csv_path)

    # Step 1 continued - inspect and clean
    df_clean = inspect_and_clean(df)

    # Step 2/3/4 - Prepare features and encode categorical variable
    X, y, encoder, final_feature_cols = prepare_features(df_clean)

    # Save encoder early (in case needed downstream)
    joblib.dump(encoder, ENCODER_PATH)
    logger.info("Saved encoder early to %s", ENCODER_PATH)

    # Step 5 - Train-test split
    X_train, X_test, y_train, y_test = split_data(X, y)

    # Step 6 & 7 - Model selection & training
    clf = train_model(X_train, y_train)

    # Step 8 - Evaluation
    evaluate_model(clf, X_test, y_test)

    # Step 9 - Save model, encoder, and feature order
    save_artifacts(clf, encoder, final_feature_cols)

    # Step 10 - Final output
    print("Post-session completion model trained and saved successfully")


if __name__ == "__main__":
    main()
