"""
MentalMesh — Journal Routes (IMPLEMENTED)
POST /journal — Submit journal, run AI pipeline, return Mira response
GET  /journal/{user_id} — Fetch journal history
"""
from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException
from models.journal import JournalEntry, JournalResponse
from agents.emotion_detector import EmotionDetectorAgent
from agents.trigger_extractor import TriggerExtractorAgent
from agents.mesh_builder import MeshBuilderAgent
from agents.mesh_score import MeshScoreAgent
from services.appwrite_service import AppwriteService
from services.groq_service import chat_with_mira

router = APIRouter()

# Singletons
_emotion_agent = EmotionDetectorAgent()
_trigger_agent = TriggerExtractorAgent()
_mesh_builder = MeshBuilderAgent()
_mesh_score_agent = MeshScoreAgent()
_fb = AppwriteService()


@router.post("/", response_model=JournalResponse)
async def submit_journal(entry: JournalEntry):
    if not entry.text or not entry.text.strip():
        raise HTTPException(status_code=422, detail="Journal text cannot be empty")

    # Step 1 — Emotion detection
    emotion_result = _emotion_agent.detect(entry.text)
    emotion = emotion_result["emotion"]
    sentiment_score = emotion_result["sentiment_score"]
    intensity = emotion_result["intensity"]

    # Step 2 — Trigger extraction
    triggers = _trigger_agent.extract(entry.text)
    trigger_labels = [t["trigger"] for t in triggers]

    # Step 3 — Mesh graph update
    _mesh_builder.build(entry.user_id, emotion, triggers, sentiment_score)

    # Step 4 — Mesh Score recalculation
    _mesh_score_agent.calculate(entry.user_id)

    # Step 5 — Mira response
    mira_response = chat_with_mira(entry.text, history=entry.history)

    # Step 6 — Persist to Firestore
    journal_doc = {
        "text": entry.text,
        "emotion": emotion,
        "sentiment_score": sentiment_score,
        "intensity": intensity,
        "triggers": trigger_labels,
        "mira_response": mira_response,
    }
    journal_id = _fb.add_journal(entry.user_id, journal_doc)

    return JournalResponse(
        journal_id=journal_id,
        user_id=entry.user_id,
        text=entry.text,
        emotion=emotion,
        sentiment_score=sentiment_score,
        intensity=intensity,
        triggers=trigger_labels,
        mira_response=mira_response,
        timestamp=datetime.now(timezone.utc),
    )


@router.get("/{user_id}")
async def get_journals(user_id: str, limit: int = 20):
    journals = _fb.get_journals(user_id, limit=limit)
    return {"journals": journals, "count": len(journals)}
