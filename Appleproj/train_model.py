#!/usr/bin/env python3
"""
Train & save a RandomForestRegressor that predicts procrastination risk (0-1).

SAFE VERSION (FastAPI compatible)
- Uses sklearn LabelEncoder
- Handles NaN safely
- Stratified split
"""

import os
import sys
import argparse
import numpy as np
import pandas as pd
from sklearn.model_selection import StratifiedShuffleSplit
from sklearn.preprocessing import LabelEncoder
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error
import joblib

# ----------------------- Config -----------------------

DATA_PATH = "sessions.csv"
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

# ----------------------- Helpers -----------------------

def stratified_split_safe(X, y):
    bins = pd.cut(y, bins=[-0.01, 0.3, 0.7, 1.01], labels=False)

    sss = StratifiedShuffleSplit(
        n_splits=1,
        test_size=TEST_SIZE,
        random_state=RANDOM_STATE
    )

    for train_idx, test_idx in sss.split(X, bins):
        return (
            X.iloc[train_idx],
            X.iloc[test_idx],
            y.iloc[train_idx],
            y.iloc[test_idx],
        )

# ----------------------- Main -----------------------

def main(mode, n_estimators, max_depth, min_samples_leaf):

    os.makedirs(MODEL_DIR, exist_ok=True)

    if not os.path.exists(DATA_PATH):
        print("ERROR: sessions.csv not found")
        sys.exit(1)

    df = pd.read_csv(DATA_PATH)

    print("\nFirst 5 rows:")
    print(df.head())

    print("\nMissing values:")
    print(df.isnull().sum())

    # Drop missing required rows
    df.dropna(subset=REQUIRED_COLUMNS, inplace=True)

    # ---------------- TARGET CREATION (SAFE) ----------------

    df["focus_score"] = pd.to_numeric(df["focus_score"], errors="coerce")
    df = df.dropna(subset=["focus_score"])

    df["risk_score"] = 1.0 - df["focus_score"]

    df = df.replace([np.inf, -np.inf], np.nan)
    df = df.dropna(subset=["risk_score"])

    df["risk_score"] = df["risk_score"].clip(0.0, 1.0)

    # ---------------- Features ----------------

    if mode == "real_time":
        feature_cols = ["time_of_day", "task_type", "planned_minutes"]

    elif mode == "post_session":
        feature_cols = ["time_of_day", "task_type", "planned_minutes", "actual_minutes"]

    else:
        raise ValueError("Mode must be real_time or post_session")

    X = df[feature_cols].copy()
    y = df["risk_score"].copy()

    # ---------------- Encode task_type ----------------

    encoder = LabelEncoder()
    X["task_type"] = encoder.fit_transform(X["task_type"].astype(str))

    # Save encoder + feature order
    joblib.dump(encoder, ENCODER_PATH)
    joblib.dump(list(X.columns), FEATURE_ORDER_PATH)

    # ---------------- Train/Test Split ----------------

    X_train, X_test, y_train, y_test = stratified_split_safe(X, y)

    # ---------------- Model ----------------

    model = RandomForestRegressor(
        n_estimators=n_estimators,
        max_depth=max_depth,
        min_samples_leaf=min_samples_leaf,
        random_state=RANDOM_STATE,
        n_jobs=-1
    )

    model.fit(X_train, y_train)

    # ---------------- Evaluation ----------------

    preds = model.predict(X_test)
    preds = np.clip(preds, 0, 1)

    mae = mean_absolute_error(y_test, preds)

    print("\nMAE:", round(mae, 4))

    # ---------------- Save ----------------

    joblib.dump(model, MODEL_PATH)

    metadata = {
        "model": "RandomForestRegressor",
        "mode": mode,
        "features": list(X.columns),
        "mae": float(mae),
        "rows_used": int(len(df))
    }

    joblib.dump(metadata, META_PATH)

    print("\nProcrastination model trained and saved successfully")
    print("Model:", MODEL_PATH)
    print("Encoder:", ENCODER_PATH)
    print("Feature order:", FEATURE_ORDER_PATH)
    print("Metadata:", META_PATH)


# ---------------- CLI ----------------

if __name__ == "__main__":

    parser = argparse.ArgumentParser()

    parser.add_argument("--mode", default="real_time")
    parser.add_argument("--n_estimators", type=int, default=100)
    parser.add_argument("--max_depth", type=int, default=None)
    parser.add_argument("--min_samples_leaf", type=int, default=1)

    args = parser.parse_args()

    main(
        mode=args.mode,
        n_estimators=args.n_estimators,
        max_depth=args.max_depth,
        min_samples_leaf=args.min_samples_leaf
    )
