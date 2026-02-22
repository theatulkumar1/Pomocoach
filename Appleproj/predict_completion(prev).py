import os
import joblib
import numpy as np
import pandas as pd
from sklearn.preprocessing import LabelEncoder

# ---------------- PATHS ----------------

MODEL_PATH = "model/session_completion_model.pkl"
ENCODER_PATH = "model/task_encoder_model2.pkl"
FEATURE_ORDER_PATH = "model/feature_order_model2.pkl"

# ---------------- LOAD ARTIFACTS ----------------

model = joblib.load(MODEL_PATH)
encoder = joblib.load(ENCODER_PATH)
feature_order = joblib.load(FEATURE_ORDER_PATH)

print("Model 2 loaded successfully")
print("Expected features:", feature_order)


# ---------------- PREDICTION FUNCTION ----------------

def predict_completion(
    time_of_day,
    task_type,
    planned_minutes,
    actual_minutes,
    breaks_taken,
    distraction_count,
    energy_level
):
    """
    Predict session completion probability and label
    """

    # Encode task_type
    task_encoded = encoder.transform([str(task_type)])[0]

    # Create input dictionary
    input_dict = {
        "time_of_day": int(time_of_day),
        "task_type_encoded": int(task_encoded),
        "planned_minutes": int(planned_minutes),
        "actual_minutes": int(actual_minutes),
        "breaks_taken": int(breaks_taken),
        "distraction_count": int(distraction_count),
        "energy_level": int(energy_level),
    }

    # Arrange inputs in trained feature order
    input_list = [input_dict[col] for col in feature_order]

    # Convert to DataFrame (avoids sklearn warnings)
    input_df = pd.DataFrame([input_list], columns=feature_order)

    # Predict probability
    completion_prob = model.predict_proba(input_df)[0][1]

    # Predict class
    completion_label = model.predict(input_df)[0]

    return float(completion_prob), int(completion_label)


# ---------------- TEST RUN ----------------

if __name__ == "__main__":
    prob, label = predict_completion(
        time_of_day=21,
        task_type="Coding",
        planned_minutes=60,
        actual_minutes=52,
        breaks_taken=1,
        distraction_count=3,
        energy_level=4
    )

    print("Completion Probability:", round(prob, 3))
    print("Completion Prediction:", "COMPLETED" if label == 1 else "NOT COMPLETED")
