# advisor_engine.py
"""
MODEL-3 : Smart Productivity Advisor
Decision engine using Model-1 and Model-2 outputs
"""

def log_version():
    """Log the advisor engine version"""
    return "advisor_engine v1.0"

def log_session(**kwargs):
    """
    Log session data for tracking
    
    Args:
        **kwargs: Flexible keyword arguments for session data
                  (e.g., risk, completion_prob, strategy, etc.)
    Returns:
        dict: Logged session confirmation
    """
    # You can expand this to actually log to a file or database
    return {
        "status": "logged",
        "data": kwargs,
        "message": "Session data recorded successfully"
    }

def recommend_strategy(risk_score: float, completion_prob: float):
    """
    Inputs:
      risk_score        -> from Model-1 (0–1)
      completion_prob   -> from Model-2 (0–1)
    Returns:
      dict recommendation
    """
    # High risk + Low completion
    if risk_score >= 0.7 and completion_prob <= 0.4:
        return {
            "strategy": "POMODORO",
            "session_length": 20,
            "break_length": 5,
            "message": "High distraction risk detected. Use short focused sessions."
        }
    # Medium risk
    elif 0.4 <= risk_score < 0.7:
        return {
            "strategy": "FOCUS_BLOCK",
            "session_length": 40,
            "break_length": 10,
            "message": "Moderate risk. Work in focused blocks with controlled breaks."
        }
    # Low risk + High completion
    elif risk_score < 0.4 and completion_prob >= 0.7:
        return {
            "strategy": "DEEP_WORK",
            "session_length": 60,
            "break_length": 15,
            "message": "Great focus predicted. Try deep work mode."
        }
    # Fallback
    else:
        return {
            "strategy": "NORMAL",
            "session_length": 30,
            "break_length": 5,
            "message": "Balanced workload recommended."
        }