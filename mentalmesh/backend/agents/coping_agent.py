"""
MentalMesh — Coping Agent (IMPLEMENTED)
Maps emotions to coping strategies and logs completions.
"""
from services.appwrite_service import AppwriteService
from agents.mesh_score import MeshScoreAgent


STRATEGIES = {
    "anxiety":  ["breathing_exercise", "grounding_technique", "body_scan"],
    "sadness":  ["journaling", "support_circle_message", "body_scan"],
    "anger":    ["breathing_exercise", "body_scan", "grounding_technique"],
    "fear":     ["breathing_exercise", "grounding_technique", "body_scan"],
    "disgust":  ["journaling", "body_scan"],
    "surprise": ["body_scan", "journaling"],
    "joy":      ["gratitude_log", "journaling"],
    "calm":     ["gratitude_log", "body_scan"],
    "neutral":  ["journaling", "mood_check"],
}


class CopingAgent:
    def __init__(self):
        self.fb = AppwriteService()
        self.mesh_agent = MeshScoreAgent()

    def recommend(self, emotion: str, intensity: float) -> list[dict]:
        """
        Return ordered coping strategy recommendations.
        High-intensity → breathing/grounding first.
        Returns: [{id, label, description, duration_minutes}]
        """
        base = STRATEGIES.get(emotion, STRATEGIES["neutral"])

        # High intensity: ensure breathing is first
        if intensity > 0.7 and "breathing_exercise" in base and base[0] != "breathing_exercise":
            base = ["breathing_exercise"] + [s for s in base if s != "breathing_exercise"]

        return [STRATEGY_META[s] for s in base if s in STRATEGY_META]

    def log_completion(self, user_id: str, strategy: str) -> float:
        """Log coping session and return updated Mesh Score."""
        self.fb.add_coping_log(user_id, strategy)
        return self.mesh_agent.calculate(user_id)


STRATEGY_META = {
    "breathing_exercise": {
        "id": "breathing_exercise",
        "label": "4-4 Breathing",
        "description": "Breathe in for 4 counts, hold for 4, exhale for 4. Calms the nervous system.",
        "duration_minutes": 5,
    },
    "grounding_technique": {
        "id": "grounding_technique",
        "label": "5-4-3-2-1 Grounding",
        "description": "Name 5 things you see, 4 touch, 3 hear, 2 smell, 1 taste.",
        "duration_minutes": 3,
    },
    "body_scan": {
        "id": "body_scan",
        "label": "Body Scan Meditation",
        "description": "Slowly move your awareness from head to feet, releasing tension.",
        "duration_minutes": 10,
    },
    "journaling": {
        "id": "journaling",
        "label": "Free Journaling",
        "description": "Write freely for 5 minutes without judgment.",
        "duration_minutes": 5,
    },
    "support_circle_message": {
        "id": "support_circle_message",
        "label": "Reach Out",
        "description": "Send a message to someone in your support circle.",
        "duration_minutes": 2,
    },
    "gratitude_log": {
        "id": "gratitude_log",
        "label": "Gratitude Log",
        "description": "List 3 things you're grateful for right now.",
        "duration_minutes": 3,
    },
    "mood_check": {
        "id": "mood_check",
        "label": "Mood Check-In",
        "description": "Log how you're feeling and notice patterns.",
        "duration_minutes": 1,
    },
}
