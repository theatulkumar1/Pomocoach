#!/usr/bin/env python3
"""
predict_module.py

Load saved model artifacts and provide a safe predict_risk(...) function.
Designed to match the SafeLabelEncoder used during training so joblib
can successfully unpickle the encoder.

Run as:
    python predict_module.py
"""

import os
import sys
import joblib
import numpy as np
import pandas as pd
from sklearn.preprocessing import LabelEncoder

# ------------------ IMPORTANT: define the same class used during training ------------------
class SafeLabelEncoder:
    """
    Minimal re-definition of the SafeLabelEncoder used during training.
    This must exist at top-level so joblib/pickle can find it when loading.
    """
    def __init__(self):
        self.le = LabelEncoder()
        self.unknown_replacement_index = 0
        self.fitted = False

    def fit(self, X):
        Xs = pd.Series(list(X)).astype(str)
        self.le.fit(Xs)
        mode_label = Xs.mode().iloc[0]
        self.unknown_replacement_index = int(self.le.transform([mode_label])[0])
        self.fitted = True
        return self

    def transform(self, X):
        if not self.fitted:
            # If object was unpickled after fit, fitted should already be True.
            # We still handle it gracefully by attempting to use LabelEncoder directly.
            try:
                Xs = pd.Series(list(X)).astype(str)
                return self.le.transform(Xs)
            except Exception:
                # fallback: map unknowns to 0
                return np.array([0 for _ in X], dtype=int)
        mapping = {lab: idx for idx, lab in enumerate(self.le.classes_)}
        return np.array([mapping.get(str(x), self.unknown_replacement_index) for x in X], dtype=int)

    def fit_transform(self, X):
        self.fit(X)
        return self.transform(X)


# ------------------ Paths ------------------
MODEL_PATH = os.path.join("model", "procrastination_model.pkl")
ENCODER_PATH = os.path.join("model", "task_encoder.pkl")
FEATURE_ORDER_PATH = os.path.join("model", "feature_order.pkl")


# ------------------ Safe loader ------------------
def load_artifact(path, name):
    if not os.path.exists(path):
        raise FileNotFoundError(f"{name} not found at: {path}")
    return joblib.load(path)


try:
    model = load_artifact(MODEL_PATH, "Model")
    encoder = load_artifact(ENCODER_PATH, "Encoder")
    feature_order = load_artifact(FEATURE_ORDER_PATH, "Feature order")
except Exception as e:
    print("Error loading artifacts:", e, file=sys.stderr)
    raise

print("Model loaded successfully. Features expected:", feature_order)


# ------------------ Prediction function ------------------
def predict_risk(time_of_day, task_type, planned_minutes, actual_minutes=None):
    """
    Predicts and returns a risk score clipped to [0, 1].
    - time_of_day: int 0-23
    - task_type: string
    - planned_minutes: int >= 0
    - actual_minutes: int >= 0 (only required if model expects it)
    """

    # --- sanitize numeric inputs ---
    try:
        time_of_day = int(float(time_of_day))
    except Exception:
        raise ValueError("time_of_day must be numeric (0-23).")
    time_of_day = max(0, min(23, time_of_day))

    try:
        planned_minutes = int(float(planned_minutes))
    except Exception:
        raise ValueError("planned_minutes must be numeric (>=0).")
    planned_minutes = max(0, planned_minutes)

    if "actual_minutes" in feature_order:
        if actual_minutes is None:
            raise ValueError("This saved model expects 'actual_minutes'. Provide actual_minutes or use the 'real_time' model.")
        try:
            actual_minutes = int(float(actual_minutes))
        except Exception:
            raise ValueError("actual_minutes must be numeric (>=0).")
        actual_minutes = max(0, actual_minutes)

    # --- encode categorical safely ---
    try:
        task_encoded_arr = encoder.transform([str(task_type)])
        task_encoded = int(task_encoded_arr[0])
    except Exception as e:
        # If encoder fails, attempt a fallback: map to most frequent index 0
        task_encoded = 0

    # --- build input in required feature order ---
    input_dict = {
        "time_of_day": time_of_day,
        "task_type": task_encoded,
        "planned_minutes": planned_minutes,
        "actual_minutes": actual_minutes
    }

    try:
        input_list = [input_dict[col] for col in feature_order]
    except KeyError as ke:
        raise KeyError(f"Saved feature_order contains unknown feature {ke}. feature_order={feature_order}")

    input_array = np.array([input_list], dtype=float)

    # --- model predict and clamp ---
    pred = model.predict(input_array)[0]
    risk_score = float(np.clip(pred, 0.0, 1.0))
    return risk_score


# ------------------ CLI demo ------------------
if __name__ == "__main__":
    # Prepare sample values depending on whether the model expects actual_minutes
    sample = {"time_of_day": 22, "task_type": "Coding", "planned_minutes": 60}
    if "actual_minutes" in feature_order:
        sample["actual_minutes"] = 55

    try:
        score = predict_risk(**sample)
        print("Predicted Procrastination Risk:", round(score, 3))
    except Exception as e:
        print("Prediction failed:", e, file=sys.stderr)
        raise
