#!/usr/bin/env python3
"""
predict_module.py - inference module with a fix for pickle __main__ issue.

Save this file in your Appleproj folder (replace existing predict_module.py).
Run from project folder (NOT inside Python REPL):
    python predict_module.py
Or start your API (uvicorn) after verifying it runs:
    uvicorn app:app --host 0.0.0.0 --port 8000
"""

import os
import sys
import joblib
import numpy as np
import pandas as pd
from sklearn.preprocessing import LabelEncoder

# ------------------ Re-declare SafeLabelEncoder (must match training) ------------------
class SafeLabelEncoder:
    """
    Minimal re-definition of the SafeLabelEncoder used during training.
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
            try:
                Xs = pd.Series(list(X)).astype(str)
                return self.le.transform(Xs)
            except Exception:
                return np.array([0 for _ in X], dtype=int)
        mapping = {lab: idx for idx, lab in enumerate(self.le.classes_)}
        return np.array([mapping.get(str(x), self.unknown_replacement_index) for x in X], dtype=int)

    def fit_transform(self, X):
        self.fit(X)
        return self.transform(X)


# ------------------ Inject into __main__ so pickle can find it ------------------
# This is the crucial hack to resolve: "module '__main__' has no attribute 'SafeLabelEncoder'"
try:
    main_mod = sys.modules.get("__main__")
    if main_mod is None:
        import importlib
        main_mod = importlib.import_module("__main__")
    # Attach the name so pickle/unpickle finds it under __main__.SafeLabelEncoder
    setattr(main_mod, "SafeLabelEncoder", SafeLabelEncoder)
except Exception:
    # non-fatal; loading may still succeed if pickle stores a different path
    pass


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

    # sanitize numeric inputs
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

    # encode categorical safely
    try:
        task_encoded_arr = encoder.transform([str(task_type)])
        task_encoded = int(task_encoded_arr[0])
    except Exception:
        task_encoded = 0

    # build input in required feature order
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

    # use numpy array for prediction (sklearn will accept this)
    input_array = np.array([input_list], dtype=float)

    pred = model.predict(input_array)[0]
    risk_score = float(np.clip(pred, 0.0, 1.0))
    return risk_score


# ------------------ CLI demo ------------------
if __name__ == "__main__":
    sample = {
        "time_of_day": 22,
        "task_type": "Coding",
        "planned_minutes": 60,
        "actual_minutes": 45
    }

    risk = predict_risk(**sample)
    print("Predicted procrastination risk:", risk)
