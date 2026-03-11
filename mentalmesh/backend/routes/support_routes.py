"""
MentalMesh — Support Routes (IMPLEMENTED)
POST /support/message       — Send support circle message
GET  /support/messages/{uid} — Get conversation history
"""
from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from services.appwrite_service import AppwriteService

router = APIRouter()
_fb = AppwriteService()


class SupportMessage(BaseModel):
    sender: str
    receiver: str
    message: str


class SupportMessageResponse(BaseModel):
    message_id: str
    sender: str
    receiver: str
    message: str
    timestamp: datetime


@router.post("/message", response_model=SupportMessageResponse)
async def send_message(msg: SupportMessage):
    if not msg.message.strip():
        raise HTTPException(status_code=422, detail="Message cannot be empty")
    if msg.sender == msg.receiver:
        raise HTTPException(status_code=422, detail="Cannot message yourself")

    message_id = _fb.add_support_message({
        "sender": msg.sender,
        "receiver": msg.receiver,
        "message": msg.message,
    })

    # TODO: Trigger Firebase Cloud Messaging push notification to receiver
    # await send_fcm_notification(receiver=msg.receiver, title=f"Message from {msg.sender}", body=msg.message[:80])

    return SupportMessageResponse(
        message_id=message_id,
        sender=msg.sender,
        receiver=msg.receiver,
        message=msg.message,
        timestamp=datetime.now(timezone.utc),
    )


@router.get("/messages/{user_id}")
async def get_messages(user_id: str):
    messages = _fb.get_support_messages(user_id)
    return {"messages": messages, "count": len(messages)}


@router.post("/coping-complete")
async def log_coping_complete(user_id: str, strategy: str):
    """Log coping session completion and return updated Mesh Score."""
    from agents.coping_agent import CopingAgent
    agent = CopingAgent()
    new_score = agent.log_completion(user_id, strategy)
    return {"user_id": user_id, "strategy": strategy, "new_mesh_score": new_score}
