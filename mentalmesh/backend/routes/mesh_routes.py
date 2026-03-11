"""
MentalMesh — Mesh Routes (IMPLEMENTED)
GET /mesh        — D3-compatible graph data
GET /mesh/score  — Current Mesh Score
"""
from fastapi import APIRouter, HTTPException
from agents.mesh_builder import MeshBuilderAgent
from services.appwrite_service import AppwriteService

router = APIRouter()
_builder = MeshBuilderAgent()
_fb = AppwriteService()


@router.get("/")
async def get_mesh(user_id: str):
    """Return D3-compatible {nodes, links} graph for the user."""
    if not user_id:
        raise HTTPException(status_code=422, detail="user_id is required")
    graph = _builder.get_mesh(user_id)
    return graph


@router.get("/score")
async def get_mesh_score(user_id: str):
    """Return current Mesh Score and label."""
    user = _fb.get_user(user_id)
    score = user.get("mesh_score", 0.0) if user else 0.0

    if score >= 70:
        label = "Thriving"
    elif score >= 40:
        label = "Fair"
    else:
        label = "Needs Attention"

    return {
        "user_id": user_id,
        "mesh_score": score,
        "label": label,
        "description": f"Your emotional resilience is {label.lower()} based on this week's data.",
    }
