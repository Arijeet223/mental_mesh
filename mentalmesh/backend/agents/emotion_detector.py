"""
MentalMesh — Emotion Detector Agent (IMPLEMENTED)
"""
from services.groq_service import analyze_emotion


class EmotionDetectorAgent:
    def detect(self, text: str) -> dict:
        """
        Analyze journal text via Groq LLM.
        Returns: {emotion, sentiment_score, intensity}
        """
        if not text or not text.strip():
            return {"emotion": "neutral", "sentiment_score": 0.0, "intensity": 0.0}
        return analyze_emotion(text)
