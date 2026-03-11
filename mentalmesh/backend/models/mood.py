"""
MentalMesh — Mood Model
"""
from pydantic import BaseModel
from typing import Optional
from datetime import datetime


MOOD_LEVELS = {1: "terrible", 2: "sad", 3: "neutral", 4: "good", 5: "great"}


class MoodLog(BaseModel):
    """
    TODO:
    - Add location context (optional)
    - Add activity tag (exercise, work, social, etc.)
    """
    user_id: str
    mood: int  # 1-5 scale
    context: Optional[str] = None


class MoodResponse(BaseModel):
    mood_id: str
    user_id: str
    mood: int
    mood_label: str
    context: Optional[str]
    mesh_score: float  # updated score after logging
    timestamp: datetime
