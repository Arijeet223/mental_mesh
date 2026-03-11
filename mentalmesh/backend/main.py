"""
MentalMesh Backend — FastAPI Application (IMPLEMENTED)
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routes import journal_routes, mood_routes, mesh_routes, support_routes

app = FastAPI(
    title="MentalMesh API",
    description="AI Emotional Support Network — Backend",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Register routers ──────────────────────────────────────────────────────────
app.include_router(journal_routes.router, prefix="/journal", tags=["Journal"])
app.include_router(mood_routes.router, prefix="/mood", tags=["Mood"])
app.include_router(mesh_routes.router, prefix="/mesh", tags=["Mesh"])
app.include_router(support_routes.router, prefix="/support", tags=["Support"])


@app.get("/", tags=["Health"])
async def root():
    return {"message": "MentalMesh API is running 💜", "status": "ok", "version": "1.0.0"}


@app.get("/weekly-insight", tags=["Insight"])
async def weekly_insight(user_id: str = "demo_user_priya"):
    """Generate AI-powered weekly emotional insight."""
    from agents.insight_generator import InsightGeneratorAgent
    agent = InsightGeneratorAgent()
    return agent.generate_weekly_insight(user_id)


@app.get("/demo-seed", tags=["Demo"])
async def seed_demo_data():
    """
    Seed Priya's demo data — call once per demo session.
    Creates sample journals + mood logs + mesh nodes in Firestore.
    """
    from services.appwrite_service import AppwriteService, _demo_journals, _demo_mood_logs
    from agents.mesh_builder import MeshBuilderAgent
    from agents.mesh_score import MeshScoreAgent

    fb = AppwriteService()
    mesh = MeshBuilderAgent()
    score_agent = MeshScoreAgent()
    user_id = "demo_user_priya"

    # Create user
    fb.upsert_user(user_id, {
        "user_id": user_id,
        "name": "Priya",
        "support_circle": ["arjun", "meera"],
    })

    # Seed journals
    for j in _demo_journals(user_id):
        triggers = [{"trigger": t, "category": "other", "weight": 1.0} for t in j.get("triggers", [])]
        fb.add_journal(user_id, {k: v for k, v in j.items() if k != "journal_id"})
        mesh.build(user_id, j["emotion"], triggers, j.get("sentiment_score", 0))

    # Seed mood logs
    for m in _demo_mood_logs(user_id):
        fb.add_mood_log(user_id, {k: v for k, v in m.items() if k != "mood_id"})

    score = score_agent.calculate(user_id)
    return {"status": "Demo data seeded", "user_id": user_id, "mesh_score": score}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
