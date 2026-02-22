import joblib
import numpy as np

MODEL_PATH = "model/procrastination_model.pkl"
ENCODER_PATH = "model/task_encoder.pkl"
FEATURE_ORDER_PATH = "model/feature_order.pkl"

model = joblib.load(MODEL_PATH)
encoder = joblib.load(ENCODER_PATH)
feature_order = joblib.load(FEATURE_ORDER_PATH)

print("Model-1 loaded successfully")
print("Expected features:", feature_order)


def predict_risk(time_of_day, task_type, planned_minutes, actual_minutes=None):

    task_type = task_type.strip().title()

    try:
        task_type_encoded = encoder.transform([task_type])[0]
    except:
        task_type_encoded = 0   # SAFE fallback

    input_dict = {
        "time_of_day": int(time_of_day),
        "task_type": int(task_type_encoded),   # ✅ FIXED
        "planned_minutes": int(planned_minutes)
    }

    input_list = [input_dict[col] for col in feature_order]

    X = np.array([input_list])

    risk = model.predict(X)[0]

    risk = max(0.0, min(1.0, float(risk)))

    return risk
