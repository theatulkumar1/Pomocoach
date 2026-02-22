import joblib

MODEL_PATH = "model/session_completion_model.pkl"
ENCODER_PATH = "model/task_encoder_model2.pkl"
FEATURE_ORDER_PATH = "model/feature_order_model2.pkl"

model = joblib.load(MODEL_PATH)
encoder = joblib.load(ENCODER_PATH)
DEFAULT_FEATURE_ORDER = joblib.load(FEATURE_ORDER_PATH)

print("Model-2 loaded successfully")
print("Expected features:", DEFAULT_FEATURE_ORDER)
import numpy as np
from typing import List, Tuple, Optional, Any

# default order used when feature_order is not provided
DEFAULT_FEATURE_ORDER: List[str] = [
    "time_of_day",
    "task_type_encoded",
    "planned_minutes",
    "actual_minutes",
    "breaks_taken",
    "distraction_count",
    "energy_level",
]


def predict_completion(
    time_of_day: Any,
    task_type: Any,
    planned_minutes: Any,
    actual_minutes: Any,
    breaks_taken: Any,
    distraction_count: Any,
    energy_level: Any,
    *,
    feature_order: Optional[List[str]] = None,
    model: Optional[Any] = None,
    encoder: Optional[Any] = None,
) -> Tuple[float, str]:
    """
    Predict completion probability and label for a task.

    - feature_order: list of column names in the order the model expects.
      If None, DEFAULT_FEATURE_ORDER is used.
    - model: the trained model object (must implement predict_proba or predict),
      or leave None to use a module-level `model` variable.
    - encoder: encoder object used to transform task_type (or leave None to use module-level `encoder`).

    Returns: (probability in [0,1], label "COMPLETED"|"NOT COMPLETED")
    """

    # resolve defaults
    if feature_order is None:
        feature_order = DEFAULT_FEATURE_ORDER

    if model is None:
        model = globals().get("model")
    if encoder is None:
        encoder = globals().get("encoder")

    if model is None:
        raise ValueError("No model provided and no global 'model' found.")
    if encoder is None:
        raise ValueError("No encoder provided and no global 'encoder' found.")

    # normalize task_type and encode safely
    task_type_norm = str(task_type).strip().title()
    try:
        encoded = encoder.transform([task_type_norm])
        # encoded might be an array-like; take first element and cast to int
        task_type_encoded = int(np.asarray(encoded).ravel()[0])
    except Exception:
        # fallback: unseen category or encoder error -> safe default 0
        task_type_encoded = 0

    # build input dictionary with explicit casts
    try:
        input_dict = {
            "time_of_day": int(time_of_day),
            "task_type_encoded": int(task_type_encoded),
            "planned_minutes": int(planned_minutes),
            "actual_minutes": int(actual_minutes),
            "breaks_taken": int(breaks_taken),
            "distraction_count": int(distraction_count),
            "energy_level": int(energy_level),
        }
    except Exception as e:
        raise ValueError(f"Failed to convert inputs to integers: {e}")

    # ensure feature_order only contains known keys and create ordered list
    try:
        input_list = [input_dict[col] for col in feature_order]
    except KeyError as e:
        raise KeyError(f"feature_order contains unknown column: {e}")

    X = np.asarray([input_list], dtype=float)

    # get a probability: prefer predict_proba, otherwise try to interpret predict output
    try:
        if hasattr(model, "predict_proba"):
            prob = float(model.predict_proba(X)[0, 1])
        else:
            pred = model.predict(X)[0]
            # If predict returns a probability-like float in [0,1], use it.
            if isinstance(pred, (float, int)) and 0.0 <= float(pred) <= 1.0:
                prob = float(pred)
            else:
                # treat non-probability as class label: truthy -> 1.0, falsy -> 0.0
                prob = 1.0 if bool(pred) else 0.0
    except Exception as e:
        raise RuntimeError(f"Model prediction failed: {e}")

    prob = max(0.0, min(1.0, float(prob)))
    label = "COMPLETED" if prob >= 0.5 else "NOT COMPLETED"

    return prob, label
