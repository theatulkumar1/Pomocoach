import pandas as pd
import random

# ---------------- CONFIG ----------------

NUM_ROWS = 5000   # Change to 10000+ if needed
OUTPUT_FILE = "post_sessions.csv"

task_types = ["Coding", "DSA", "Math", "Reading", "Practice", "Revision"]

data = []

# ---------------- DATA GENERATION ----------------

for _ in range(NUM_ROWS):

    time_of_day = random.randint(6, 23)

    task_type = random.choice(task_types)

    planned_minutes = random.choice([30, 45, 60, 90, 120])

    actual_minutes = max(0, int(random.gauss(planned_minutes, planned_minutes * 0.25)))

    breaks_taken = random.randint(0, 4)

    distraction_count = random.randint(0, 10)

    energy_level = random.randint(1, 5)

    # Completion logic
    completion_ratio = actual_minutes / planned_minutes if planned_minutes > 0 else 0

    if completion_ratio > 0.9:
        session_completed = 1
    else:
        session_completed = random.choice([0, 1])

    # Focus score logic (realistic relation)
    focus_score = (
        0.5
        + (energy_level * 0.08)
        - (breaks_taken * 0.05)
        - (distraction_count * 0.03)
    )

    focus_score = max(0, min(1, round(focus_score, 2)))

    data.append([
        time_of_day,
        task_type,
        planned_minutes,
        actual_minutes,
        breaks_taken,
        distraction_count,
        energy_level,
        session_completed,
        focus_score
    ])

# ---------------- SAVE CSV ----------------

columns = [
    "time_of_day",
    "task_type",
    "planned_minutes",
    "actual_minutes",
    "breaks_taken",
    "distraction_count",
    "energy_level",
    "session_completed",
    "focus_score"
]

df = pd.DataFrame(data, columns=columns)

df.to_csv(OUTPUT_FILE, index=False)

print("Synthetic dataset created successfully")
print("Rows:", len(df))
print("Saved as:", OUTPUT_FILE)
