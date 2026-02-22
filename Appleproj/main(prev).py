# main.py
"""
Production-safe FastAPI backend serving two already-trained ML inference modules.

Run with:
    uvicorn main:api --host 0.0.0.0 --port 8000
"""

import logging
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field, conint, constr

# -------------------------------------------------------------------
# Import inference functions ONLY (do NOT load models here)
# -------------------------------------------------------------------
try:
    from predict_module import predict_risk
    from predict_completion import predict_completion
except Exception as e:
    raise ImportError(
        "Failed to import inference modules. Ensure predict_module.py and "
        "predict_completion.py exist and expose the required functions."
    ) from e

# FastAPI app (must be named exactly this)
api = FastAPI()

logger = logging.getLogger("uvicorn.error")

# -------------------------------------------------------------------
# Pydantic Schemas
# -------------------------------------------------------------------

class PreSessionRiskRequest(BaseModel):
    time_of_day: conint(ge=0, le=23)
    task_type: constr(strip_whitespace=True, min_length=1)
    planned_minutes: conint(ge=1)


class PreSessionRiskResponse(BaseModel):
    risk_score: float
    risk_level: str
    suggestion: str


class PostSessionCompletionRequest(BaseModel):
    time_of_day: conint(ge=0, le=23)
    task_type: constr(strip_whitespace=True, min_length=1)
    planned_minutes: conint(ge=1)
    actual_minutes: conint(ge=0)
    breaks_taken: conint(ge=0)
    distraction_count: conint(ge=0)
    energy_level: conint(ge=1, le=5)


class PostSessionCompletionResponse(BaseModel):
    completion_probability: float
    completion_prediction: str


# -------------------------------------------------------------------
# Helpers
# -------------------------------------------------------------------

def _validate_probability(val: float) -> float:
    try:
        prob = float(val)
    except Exception:
        raise ValueError("Model returned non-numeric probability.")

    if prob < -1e-6 or prob > 1.0 + 1e-6:
        raise ValueError(f"Probability {prob} outside expected range [0, 1].")

    return max(0.0, min(1.0, prob))


def _risk_mapping(risk: float):
    if risk < 0.33:
        return "LOW", "Good to go — proceed with your planned session."
    elif risk < 0.66:
        return "MEDIUM", "Moderate risk — try reducing distractions or scope."
    else:
        return "HIGH", "High risk — consider rescheduling or simplifying the task."


# -------------------------------------------------------------------
# Endpoints
# -------------------------------------------------------------------

@api.get("/")
async def health():
    return {"status": "Backend running"}


@api.post("/predict-risk", response_model=PreSessionRiskResponse)
async def predict_risk_endpoint(payload: PreSessionRiskRequest):
    try:
        raw_score = predict_risk(
            payload.time_of_day,
            payload.task_type,
            payload.planned_minutes,
            None,
        )
    except Exception as e:
        logger.exception("predict_risk failed")
        raise HTTPException(status_code=500, detail=f"Inference error: {str(e)}")

    try:
        score = _validate_probability(raw_score)
    except ValueError as e:
        raise HTTPException(status_code=500, detail=str(e))

    level, suggestion = _risk_mapping(score)

    return PreSessionRiskResponse(
        risk_score=score,
        risk_level=level,
        suggestion=suggestion,
    )


@api.post("/predict-completion", response_model=PostSessionCompletionResponse)
async def predict_completion_endpoint(payload: PostSessionCompletionRequest):
    try:
        # FIX: properly unpack tuple (probability, label)
        probability_raw, _label = predict_completion(
            payload.time_of_day,
            payload.task_type,
            payload.planned_minutes,
            payload.actual_minutes,
            payload.breaks_taken,
            payload.distraction_count,
            payload.energy_level,
        )
    except Exception as e:
        logger.exception("predict_completion failed")
        raise HTTPException(status_code=500, detail=f"Inference error: {str(e)}")

    try:
        probability = _validate_probability(probability_raw)
    except ValueError as e:
        raise HTTPException(status_code=500, detail=str(e))

    prediction = "COMPLETED" if probability >= 0.5 else "NOT COMPLETED"

    return PostSessionCompletionResponse(
        completion_probability=probability,
        completion_prediction=prediction,
    )
