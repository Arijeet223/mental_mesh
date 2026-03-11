"""
MentalMesh — Mesh Score Calculator Agent (IMPLEMENTED)
Composite score from mood logs + journal sentiment + coping activity.
Formula: mood(40%) + sentiment(40%) + coping(20%) → 0-100
"""
from services.appwrite_service import AppwriteService


class MeshScoreAgent:
    def __init__(self):
        self.fb = AppwriteService()

    def calculate(self, user_id: str) -> float:
        """
        Calculate and persist updated Mesh Score for user.
        Returns: score (float, 0-100)
        """
        # ── Mood component (weight 0.4) ─────────────────────────────────────────
        mood_logs = self.fb.get_mood_logs(user_id, days=7)
        if mood_logs:
            avg_mood = sum(m.get("mood", 3) for m in mood_logs) / len(mood_logs)
            mood_score = (avg_mood - 1) / 4  # normalize 1-5 → 0.0-1.0
        else:
            mood_score = 0.5  # neutral default

        # ── Sentiment component (weight 0.4) ────────────────────────────────────
        journals = self.fb.get_journals_since(user_id, days=7)
        if journals:
            avg_sentiment = sum(j.get("sentiment_score", 0.0) for j in journals) / len(journals)
            sentiment_score = (avg_sentiment + 1) / 2  # normalize -1..1 → 0..1
        else:
            sentiment_score = 0.5

        # ── Coping component (weight 0.2) ───────────────────────────────────────
        coping_logs = self.fb.get_coping_logs(user_id, days=7)
        # 1 session/day = 100% score
        coping_score = min(1.0, len(coping_logs) / 7)

        # ── Composite formula ───────────────────────────────────────────────────
        score = (mood_score * 0.4 + sentiment_score * 0.4 + coping_score * 0.2) * 100
        score = round(max(0.0, min(100.0, score)), 1)

        # Persist
        self.fb.update_mesh_score(user_id, score)
        return score
