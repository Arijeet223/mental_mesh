"""
MentalMesh — Trigger Extractor Agent (IMPLEMENTED)
"""
from services.groq_service import extract_triggers


class TriggerExtractorAgent:
    def extract(self, text: str) -> list[dict]:
        """
        Extract emotional triggers from journal text.
        Returns: [{trigger, category, weight}]
        """
        if not text or not text.strip():
            return []
        return extract_triggers(text)
