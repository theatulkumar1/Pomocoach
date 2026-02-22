# main.py
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, conint, constr
import logging
from datetime import datetime, date, timedelta
from collections import defaultdict
import threading

# Keep your real models if you want model_1 to keep working
from predict_module import predict_risk
from advisor_engine import recommend_strategy

api = FastAPI(title="Procrastination AI API")
logger = logging.getLogger("uvicorn.error")

# Allow iOS / local dev through ngrok (demo only)
api.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# -------------------- Schemas --------------------

class RiskRequest(BaseModel):
    time_of_day: conint(ge=0, le=23)
    task_type: constr(strip_whitespace=True)
    planned_minutes: conint(ge=1)

class TaskCompleteRequest(BaseModel):
    task_type: constr(strip_whitespace=True)
    planned_minutes: conint(ge=1)
    actual_minutes: conint(ge=0)
    breaks_taken: conint(ge=0)
    # optional fields omitted for simplicity; add them if you want
    # distraction_count: conint(ge=0) = 0
    # energy_level: conint(ge=1, le=5) = 3

# -------------------- In-memory analytics store (demo) --------------------
_store_lock = threading.Lock()

# subject -> total_minutes
_subject_totals = defaultdict(float)

# timeseries entries: { "date": "YYYY-MM-DD", "subject": "Coding", "minutes": 28, "risk": 0.4, "efficiency": 0.28 }
_timeseries = []

# keep last X days when returning timeseries
_TIMESERIES_DAYS = 14

# -------------------- Helpers --------------------

def clamp(val: float) -> float:
    return max(0.0, min(1.0, float(val)))

def iso_today() -> str:
    return date.today().isoformat()

def append_timeseries(subject: str, minutes: float, risk: float, efficiency: float):
    today = iso_today()
    _timeseries.append({
        "date": today,
        "subject": subject,
        "minutes": minutes,
        "risk": round(float(risk), 3),
        "efficiency": round(float(efficiency), 3)
    })

def compute_subject_distribution():
    totals = dict(_subject_totals)  # copy
    total_all = sum(totals.values()) or 1.0
    # return list of dicts sorted by minutes desc
    out = []
    for s, m in sorted(totals.items(), key=lambda kv: -kv[1]):
        out.append({"subject": s, "minutes": round(m, 2), "percent": round((m / total_all) * 100, 1)})
    return out

def compute_daily_totals(last_n_days=_TIMESERIES_DAYS):
    today = date.today()
    # build date map with zeros
    result = []
    for i in range(last_n_days-1, -1, -1):
        d = (today - timedelta(days=i)).isoformat()
        result.append({"date": d, "total_minutes": 0.0})
    # aggregate
    date_index = {item["date"]: idx for idx, item in enumerate(result)}
    for rec in _timeseries:
        d = rec["date"]
        if d in date_index:
            result[date_index[d]]["total_minutes"] += rec["minutes"]
    # round totals
    for r in result:
        r["total_minutes"] = round(r["total_minutes"], 2)
    return result

def compute_daily_efficiency(last_n_days=7):
    """Return list of { date, avg_efficiency, avg_risk } for the last `last_n_days` days."""
    today = date.today()
    result = []
    for i in range(last_n_days-1, -1, -1):
        d = (today - timedelta(days=i)).isoformat()
        result.append({"date": d, "avg_efficiency": 0.0, "avg_risk": 0.0, "count": 0})

    idx_map = {item["date"]: idx for idx, item in enumerate(result)}
    # aggregate per day
    for rec in _timeseries:
        d = rec["date"]
        if d in idx_map:
            idx = idx_map[d]
            result[idx]["avg_efficiency"] += rec.get("efficiency", 0.0)
            result[idx]["avg_risk"] += rec.get("risk", 0.0)
            result[idx]["count"] += 1
    # finalize averages
    final = []
    for r in result:
        count = r.get("count", 0) or 0
        if count > 0:
            avg_eff = round((r["avg_efficiency"] / count), 3)
            avg_risk = round((r["avg_risk"] / count), 3)
        else:
            avg_eff = 0.0
            avg_risk = 0.0
        final.append({
            "date": r["date"],
            "avg_efficiency": avg_eff,
            "avg_risk": avg_risk
        })
    return final

# -------------------- Health --------------------

@api.get("/")
def home():
    return {"api": "ok", "model_1": "loaded", "task_api": "active"}

# =================================================
# MODEL 1 (unchanged)
# =================================================

@api.post("/predict/procrastination")
def predict_procrastination(payload: RiskRequest):
    try:
        risk = predict_risk(payload.time_of_day, payload.task_type, payload.planned_minutes, None)
    except Exception as e:
        logger.exception("Risk prediction failed")
        raise HTTPException(status_code=500, detail=str(e))

    risk = clamp(risk)
    level = "LOW" if risk < 0.33 else "MEDIUM" if risk < 0.66 else "HIGH"

    advisor = recommend_strategy(risk, 0.5)
    suggestion = advisor.get("strategy") if isinstance(advisor, dict) else None
    confidence = advisor.get("confidence", 0.5) if isinstance(advisor, dict) else 0.5

    return {
        "risk_score": round(risk, 3),
        "risk_level": level,
        "suggestion": suggestion,
        "confidence": round(float(confidence), 3),
    }

# =================================================
# TASK COMPLETE (updates analytics) — demo in-memory
# =================================================

@api.post("/task/complete")
def task_complete(payload: TaskCompleteRequest):
    try:
        # compute focus score
        focus_score = payload.actual_minutes / max(payload.planned_minutes, 1)

        # compute session-level procrastination risk using predict_risk
        try:
            current_hour = datetime.now().hour
            session_risk = predict_risk(current_hour, payload.task_type, payload.planned_minutes, None)
            session_risk = clamp(session_risk)
        except Exception:
            # if model call fails, fallback to neutral risk 0.5
            session_risk = 0.5

        # define efficiency: combine focus with risk (high risk lowers effective efficiency)
        # efficiency in [0,1] : focus_score (0..inf) * (1 - risk) -> clamp to [0,1]
        raw_eff = focus_score * (1.0 - session_risk)
        efficiency = clamp(raw_eff)

        with _store_lock:
            # update totals & timeseries
            _subject_totals[payload.task_type] += payload.actual_minutes
            append_timeseries(payload.task_type, float(payload.actual_minutes), session_risk, efficiency)

            # compute updated analytics
            subjects = compute_subject_distribution()
            daily = compute_daily_totals(7)  # last 7 days for UI line chart
            eff_ts = compute_daily_efficiency(7)  # last 7 days of efficiency/risk
            overall_focus_avg = round(sum(_subject_totals.values()) / (len(_subject_totals) or 1), 2)
            completion_rate = min(1.0, sum(1 for r in _timeseries if r["minutes"] >= 0) / max(1, len(_timeseries)))  # stub
    except Exception as e:
        logger.exception("Task complete failed")
        raise HTTPException(status_code=500, detail=str(e))

    return {
        "status": "success",
        "message": "Task completed successfully 🎉",
        "task": payload.task_type,
        "focus_score": round(focus_score, 2),
        "analytics": {
            "subjects": subjects,         # list of { subject, minutes, percent }
            "daily_totals": daily,        # list of { date, total_minutes } for last 7 days
            "efficiency_timeseries": eff_ts,  # list of { date, avg_efficiency, avg_risk }
            "focus_average": overall_focus_avg,
            "completion_rate": round(completion_rate, 2)
        }
    }

# =================================================
# Analytics endpoints (optional)
# =================================================

@api.get("/analytics/subjects")
def subjects_analytics():
    with _store_lock:
        return {"subjects": compute_subject_distribution()}

@api.get("/analytics/timeseries")
def timeseries_analytics(days: int = 7):
    with _store_lock:
        return {"daily_totals": compute_daily_totals(days)}

@api.get("/analytics/efficiency")
def analytics_efficiency(days: int = 7):
    with _store_lock:
        return {"efficiency_timeseries": compute_daily_efficiency(days)}
