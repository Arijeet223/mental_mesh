"""
MentalMesh — Journal Model
"""
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime


class JournalEntry(BaseModel):
    """
    TODO:
    - Add image/audio attachment URL via Firebase Storage
    - Add tags for categorisation
    """
    user_id: str
    text: str
    history: Optional[List[dict]] = None


class JournalResponse(BaseModel):
    journal_id: str
    user_id: str
    text: str
    emotion: str
    sentiment_score: float
    intensity: float
    triggers: List[str]
    mira_response: str
    timestamp: datetime
