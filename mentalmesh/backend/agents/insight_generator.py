"""
MentalMesh — Insight Generator Agent (IMPLEMENTED)
Generates personalized weekly emotional summaries via Groq LLM.
"""
from services.appwrite_service import AppwriteService
from services.groq_service import generate_weekly_summary


class InsightGeneratorAgent:
    def __init__(self):
        self.fb = AppwriteService()

    def generate_weekly_insight(self, user_id: str) -> dict:
        """
        Aggregate last 7 days of data and generate personalized insight.
        Returns: {summary, dominant_emotion, trend, recommendations}
        """
        journals = self.fb.get_journals_since(user_id, days=7)
        mood_logs = self.fb.get_mood_logs(user_id, days=7)

        if not journals and not mood_logs:
            return {
                "summary": "Start journaling to unlock your weekly insight! Mira is ready to listen. 💜",
                "dominant_emotion": "neutral",
                "trend": "stable",
                "recommendations": [
                    "Write your first journal entry",
                    "Log your mood daily",
                    "Try a breathing exercise",
                ],
            }

        return generate_weekly_summary(journals, mood_logs)
