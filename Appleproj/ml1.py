#!/usr/bin/env python3
"""
Train & save a RandomForestRegressor that predicts procrastination risk (0-1).

Pro improvements included:
  1) Save training metadata (model_meta.pkl)
  2) Optional time-based split (provide --time_split_col)
  3) Optional RF hyperparameters via CLI for easy tuning
  4) Encoder is fitted only on TRAIN data (avoids leakage). Feature order saved from TRAIN set.
  5) Robust handling for both stratified and time-based splits.

Usage:
  python train_procrastination_model.py --mode real_time
  python train_procrastination_model.py --mode post_session --n_estimators 300 --max_depth 15 --min_samples_leaf 3

Requirements: pandas, scikit-learn, joblib, numpy
"""
import os
import sys
import argparse
from typing import Iterable, Optional, Tuple
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split, StratifiedShuffleSplit
from sklearn.preprocessing import LabelEncoder
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error
import joblib

# ----------------------- Config -----------------------
DATA_PATH = "C:\Windows\System32\study_data.xlsx"
MODEL_DIR = "model"
MODEL_PATH = os.path.join(MODEL_DIR, "procrastination_model.pkl")
ENCODER_PATH = os.path.join(MODEL_DIR, "task_encoder.pkl")
FEATURE_ORDER_PATH = os.path.join(MODEL_DIR, "feature_order.pkl")
META_PATH = os.path.join(MODEL_DIR, "model_meta.pkl")

RANDOM_STATE = 42
TEST_SIZE = 0.2
REQUIRED_COLUMNS = [
    "time_of_day",
    "task_type",
    "planned_minutes",
    "actual_minutes",
    "focus_score",
]

# ----------------- Safe Label Encoder Wrapper -----------------
class SafeLabelEncoder:
    def __init__(self):
        self.le = LabelEncoder()
        self.unknown_replacement_index = 0
        self.fitted = False

    def fit(self, X: Iterable):
        Xs = pd.Series(list(X)).astype(str)
        self.le.fit(Xs)
        mode_label = Xs.mode().iloc[0]
        self.unknown_replacement_index = int(self.le.transform([mode_label])[0])
        self.fitted = True
        return self

    def transform(self, X: Iterable) -> np.ndarray:
        if not self.fitted:
            raise ValueError("SafeLabelEncoder not fitted yet.")
        mapping = {lab: idx for idx, lab in enumerate(self.le.classes_)}
        return np.array([mapping.get(str(x), self.unknown_replacement_index) for x in X], dtype=int)

    def fit_transform(self, X: Iterable) -> np.ndarray:
        self.fit(X)
        return self.transform(X)

# ----------------------- Helpers -----------------------
def validate_dataframe(df: pd.DataFrame):
    missing = [c for c in REQUIRED_COLUMNS if c not in df.columns]
    if missing:
        raise ValueError(f"Missing required columns in CSV: {missing}")

def clamp_series(s: pd.Series, low=0.0, high=1.0) -> pd.Series:
    return s.clip(lower=low, upper=high)

def stratified_split_safe(X: pd.DataFrame, y: pd.Series, test_size=0.2, random_state=42) -> Tuple[pd.DataFrame, pd.DataFrame, pd.Series, pd.Series]:
    """
    Try StratifiedShuffleSplit on binned y. If not possible (e.g., too few samples per bin),
    fallback to regular train_test_split.
    """
    try:
        bins = pd.cut(y, bins=[-1e-8, 0.3, 0.7, 1.0], labels=False, include_lowest=True, right=True)
        counts = bins.value_counts(dropna=False)
        if (counts < 2).any() or len(y) < 4:
            raise ValueError("Not enough samples per bin for stratified split; falling back.")
        sss = StratifiedShuffleSplit(n_splits=1, test_size=test_size, random_state=random_state)
        for train_idx, test_idx in sss.split(X, bins):
            return X.iloc[train_idx].reset_index(drop=True), X.iloc[test_idx].reset_index(drop=True), \
                   y.iloc[train_idx].reset_index(drop=True), y.iloc[test_idx].reset_index(drop=True)
    except Exception:
        return train_test_split(X, y, test_size=test_size, random_state=random_state)

def time_based_split(df_full: pd.DataFrame, time_col: str, feature_cols, target_col, test_size=0.2) -> Tuple[pd.DataFrame, pd.DataFrame, pd.Series, pd.Series]:
    """
    Simple time-based split: sort by time_col asc, train on older rows, test on newer rows.
    Expects time_col to be parseable as datetime or numeric.
    Returns X_train, X_test, y_train, y_test (X frames contain feature_cols as in the original df).
    """
    if time_col not in df_full.columns:
        raise ValueError(f"time_split_col '{time_col}' not found in dataframe.")
    # copy to avoid mutating original order
    df_sorted = df_full.sort_values(by=time_col).reset_index(drop=True)
    n = len(df_sorted)
    if n < 2:
        raise ValueError("Not enough rows for time-based split.")
    split_at = int(np.floor(n * (1 - test_size)))
    if split_at < 1 or split_at >= n:
        raise ValueError("time_split_col and test_size combination produced invalid split boundary.")
    df_train = df_sorted.iloc[:split_at].reset_index(drop=True)
    df_test = df_sorted.iloc[split_at:].reset_index(drop=True)
    X_train = df_train[feature_cols].copy()
    X_test = df_test[feature_cols].copy()
    y_train = df_train[target_col].copy()
    y_test = df_test[target_col].copy()
    return X_train, X_test, y_train, y_test

# ----------------------- Main -----------------------
def main(mode: str, n_estimators:int, max_depth: Optional[int], min_samples_leaf:int, time_split_col: Optional[str]):
    os.makedirs(MODEL_DIR, exist_ok=True)

    if not os.path.exists(DATA_PATH):
        print(f"ERROR: {DATA_PATH} not found.", file=sys.stderr)
        sys.exit(1)

    df = pd.read_csv(DATA_PATH)
    print("First 5 rows:")
    print(df.head(5).to_string(index=False))
    print("\nMissing values per column:")
    print(df.isnull().sum().to_string())

    validate_dataframe(df)
    # Drop rows with missing important fields
    df.dropna(subset=REQUIRED_COLUMNS, inplace=True)

    # Step 2: Create target
    df["risk_score"] = 1.0 - pd.to_numeric(df["focus_score"], errors="coerce")
    df.dropna(subset=["risk_score"], inplace=True)
    df["risk_score"] = clamp_series(df["risk_score"], 0.0, 1.0)

    # Step 3: Feature selection
    if mode == "real_time":
        feature_cols = ["time_of_day", "task_type", "planned_minutes"]
    elif mode == "post_session":
        feature_cols = ["time_of_day", "task_type", "planned_minutes", "actual_minutes"]
    else:
        raise ValueError("mode must be 'real_time' or 'post_session'")

    # --- SPLIT BEFORE ENCODING (encoder must be trained on TRAIN data only) ---
    if time_split_col:
        try:
            X_train, X_test, y_train, y_test = time_based_split(df, time_split_col, feature_cols, "risk_score", test_size=TEST_SIZE)
        except Exception as e:
            print(f"Warning: time-based split failed ({e}). Falling back to stratified/random split.")
            X_raw = df[feature_cols].copy()
            y = df["risk_score"].copy()
            X_train, X_test, y_train, y_test = stratified_split_safe(X_raw, y, test_size=TEST_SIZE, random_state=RANDOM_STATE)
    else:
        X_raw = df[feature_cols].copy()
        y = df["risk_score"].copy()
        X_train, X_test, y_train, y_test = stratified_split_safe(X_raw, y, test_size=TEST_SIZE, random_state=RANDOM_STATE)

    # Sanitize numeric fields on both train and test AFTER split
    def sanitize_numeric(df_x: pd.DataFrame) -> pd.DataFrame:
        df_x = df_x.copy()
        if "time_of_day" in df_x.columns:
            df_x["time_of_day"] = pd.to_numeric(df_x["time_of_day"], errors="coerce").fillna(0).astype(int).clip(0, 23)
        if "planned_minutes" in df_x.columns:
            df_x["planned_minutes"] = pd.to_numeric(df_x["planned_minutes"], errors="coerce").fillna(0).astype(int).clip(lower=0)
        if "actual_minutes" in df_x.columns:
            df_x["actual_minutes"] = pd.to_numeric(df_x["actual_minutes"], errors="coerce").fillna(0).astype(int).clip(lower=0)
        if "task_type" in df_x.columns:
            df_x["task_type"] = df_x["task_type"].astype(str)
        return df_x

    X_train = sanitize_numeric(X_train)
    X_test = sanitize_numeric(X_test)

    # Step 4: Encode categorical USING TRAIN data only
    encoder = SafeLabelEncoder()
    encoder.fit(X_train["task_type"])
    X_train["task_type"] = encoder.transform(X_train["task_type"])
    X_test["task_type"] = encoder.transform(X_test["task_type"])  # safe transform for unseen -> fallback
    joblib.dump(encoder, ENCODER_PATH)

    # Save feature order FROM TRAIN set (important)
    joblib.dump(list(X_train.columns), FEATURE_ORDER_PATH)

    # Step 5: Model selection (parameters optionally tunable)
    model = RandomForestRegressor(
        n_estimators=n_estimators,
        max_depth=(None if max_depth is None else int(max_depth)),
        min_samples_leaf=max(1, int(min_samples_leaf)),
        random_state=RANDOM_STATE,
        n_jobs=-1
    )

    # Step 6: Train
    model.fit(X_train, y_train)

    # Step 7: Evaluate
    preds = model.predict(X_test)
    preds = np.clip(preds, 0.0, 1.0)
    mae = mean_absolute_error(y_test, preds)
    print(f"\nMean Absolute Error (MAE) on test set: {mae:.6f}")

    # Step 8: Save model & metadata
    joblib.dump(model, MODEL_PATH)

    metadata = {
        "model_type": "RandomForestRegressor",
        "mode": mode,
        "features": list(X_train.columns),
        "mae": float(mae),
        "rows_used": int(len(df)),
        "n_estimators": int(n_estimators),
        "max_depth": None if max_depth is None else int(max_depth),
        "min_samples_leaf": int(min_samples_leaf),
        "random_state": int(RANDOM_STATE)
    }
    joblib.dump(metadata, META_PATH)

    # Step 9: Output confirmation (exact required string)
    print("\nProcrastination model trained and saved successfully")
    print(f"Model path: {MODEL_PATH}")
    print(f"Encoder path: {ENCODER_PATH}")
    print(f"Feature order path: {FEATURE_ORDER_PATH}")
    print(f"Metadata path: {META_PATH}")
    print(f"Trained mode: {mode}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Train procrastination risk model with pro improvements.")
    parser.add_argument("--mode", choices=["real_time", "post_session"], default="real_time",
                        help="real_time = exclude actual_minutes (start-session). post_session = include actual_minutes.")
    parser.add_argument("--n_estimators", type=int, default=100, help="RandomForest n_estimators (default 100)")
    parser.add_argument("--max_depth", type=int, default=None, help="RandomForest max_depth (default None)")
    parser.add_argument("--min_samples_leaf", type=int, default=1, help="RandomForest min_samples_leaf (default 1)")
    parser.add_argument("--time_split_col", type=str, default=None,
                        help="Optional column name to use for time-based split (train older / test newer).")
    args = parser.parse_args()
    main(mode=args.mode, n_estimators=args.n_estimators, max_depth=args.max_depth,
         min_samples_leaf=args.min_samples_leaf, time_split_col=args.time_split_col)
