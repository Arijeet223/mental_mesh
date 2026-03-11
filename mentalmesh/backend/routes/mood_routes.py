"""
MentalMesh — Mood Routes (IMPLEMENTED)
POST /mood       — Log mood and recalculate Mesh Score
GET  /mood/{uid} — Mood history
"""
from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException
from models.mood import MoodLog, MoodResponse, MOOD_LEVELS
from agents.mesh_score import MeshScoreAgent
from services.appwrite_service import AppwriteService

router = APIRouter()
_fb = AppwriteService()
_score_agent = MeshScoreAgent()


@router.post("/", response_model=MoodResponse)
async def log_mood(mood: MoodLog):
    if mood.mood not in range(1, 6):
        raise HTTPException(status_code=422, detail="Mood must be between 1 and 5")

    # Persist mood log
    mood_id = _fb.add_mood_log(mood.user_id, {
        "mood": mood.mood,
        "mood_label": MOOD_LEVELS[mood.mood],
        "context": mood.context or "",
    })

    # Recalculate Mesh Score
    new_score = _score_agent.calculate(mood.user_id)

    return MoodResponse(
        mood_id=mood_id,
        user_id=mood.user_id,
        mood=mood.mood,
        mood_label=MOOD_LEVELS[mood.mood],
        context=mood.context,
        mesh_score=new_score,
        timestamp=datetime.now(timezone.utc),
    )


@router.get("/{user_id}")
async def get_mood_history(user_id: str, days: int = 7):
    logs = _fb.get_mood_logs(user_id, days=days)
    return {"mood_logs": logs, "count": len(logs)}
