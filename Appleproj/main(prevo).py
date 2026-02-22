# main.py
"""
FastAPI backend for Procrastination AI
Serves:
1) Pre-session risk model
2) Post-session completion model

Run:
uvicorn main:api --reload
"""
from advisor_engine import recommend_strategy
import logging
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, conint, constr

# ------------------------------------------------
# Import inference functions (DO NOT load models here)
# ------------------------------------------------

try:
    from predict_module import predict_risk
    from predict_completion import predict_completion
    from advisor_engine import recommend_strategy

except Exception as e:
    raise ImportError(
        "Cannot import predict_module or predict_completion"
    ) from e


# ------------------------------------------------
# FastAPI app (IMPORTANT: variable name = api)
# ------------------------------------------------

api = FastAPI(title="Procrastination AI API")
@api.get("/health")
def health():
    return {
        "api": "ok",
        "model_1": "loaded",
        "model_2": "loaded"
    }


logger = logging.getLogger("uvicorn.error")


# ------------------------------------------------
# Request Schemas
# ------------------------------------------------

class PreSessionRiskRequest(BaseModel):
    time_of_day: conint(ge=0, le=23)
    task_type: constr(strip_whitespace=True, min_length=1)
    planned_minutes: conint(ge=1)


class PostSessionCompletionRequest(BaseModel):
    time_of_day: conint(ge=0, le=23)
    task_type: constr(strip_whitespace=True, min_length=1)
    planned_minutes: conint(ge=1)
    actual_minutes: conint(ge=0)
    breaks_taken: conint(ge=0)
    distraction_count: conint(ge=0)
    energy_level: conint(ge=1, le=5)


# ------------------------------------------------
# Helpers
# ------------------------------------------------

def clamp_probability(val):
    try:
        val = float(val)
    except:
        raise ValueError("Invalid probability value")

    if val < 0:
        return 0.0
    if val > 1:
        return 1.0

    return val


def risk_mapper(score):
    if score < 0.33:
        return "LOW", "Good focus — proceed normally"
    elif score < 0.66:
        return "MEDIUM", "Reduce distractions"
    else:
        return "HIGH", "Split task or take short break"


# ------------------------------------------------
# Routes
# ------------------------------------------------

@api.get("/")
def home():
    return {"status": "API Running Successfully"}


# ---------- MODEL 1 (Pre-session risk) ----------

@api.post("/predict-risk")
def predict_risk_api(payload: PreSessionRiskRequest):

    try:
        raw_score = predict_risk(
            payload.time_of_day,
            payload.task_type,
            payload.planned_minutes,
            None
        )
    except Exception as e:
        logger.exception("Risk prediction failed")
        raise HTTPException(status_code=500, detail=str(e))

    score = clamp_probability(raw_score)

    level, suggestion = risk_mapper(score)

    return {
        "risk_score": round(score, 3),
        "risk_level": level,
        "suggestion": suggestion
    }


# ---------- MODEL 2 (Post-session completion) ----------

@api.post("/predict-completion")
def predict_completion_api(payload: PostSessionCompletionRequest):

    try:
        prob, label = predict_completion(
            payload.time_of_day,
            payload.task_type,
            payload.planned_minutes,
            payload.actual_minutes,
            payload.breaks_taken,
            payload.distraction_count,
            payload.energy_level,
        )
    except Exception as e:
        logger.exception("Completion prediction failed")
        raise HTTPException(status_code=500, detail=str(e))

    prob = clamp_probability(prob)

    result = "COMPLETED" if prob >= 0.5 else "NOT COMPLETED"

    return {
        "completion_probability": round(prob, 3),
        "completion_prediction": result
    }

# ---------- ADVISOR ENGINE (SMART STRATEGY) ----------

@api.post("/smart-advice")
def smart_advice(payload: PostSessionCompletionRequest):

    try:
        # ---------- Model 1 (risk) ----------
        risk = predict_risk(
            payload.time_of_day,
            payload.task_type,
            payload.planned_minutes,
            None
        )

        # ---------- Model 2 (completion) ----------
        completion_prob, _ = predict_completion(
            payload.time_of_day,
            payload.task_type,
            payload.planned_minutes,
            payload.actual_minutes,
            payload.breaks_taken,
            payload.distraction_count,
            payload.energy_level,
        )

        # ---------- Advisor ----------
        strategy = recommend_strategy(risk, completion_prob)
        from advisor_engine import log_session

        # Temporary auto success flag (later from frontend)
        success_flag = completion_prob >= 0.5

        log_session(
            risk=risk,
            completion_prob=completion_prob,
            strategy=strategy["strategy"],
            success=success_flag
        )
        

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

    return {
        "risk_score": round(risk, 3),
        "completion_probability": round(completion_prob, 3),
        "recommended_strategy": strategy
    }
