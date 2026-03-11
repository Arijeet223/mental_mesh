"""
MentalMesh — Appwrite Service (IMPLEMENTED)
All Appwrite CRUD operations for the MentalMesh backend.
"""

import os
from datetime import datetime, timezone, timedelta
from typing import Optional
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.query import Query
from appwrite.exception import AppwriteException
from appwrite.id import ID
from config import settings

class AppwriteService:
    _instance = None

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
            cls._instance._initialized = False
        return cls._instance

    def __init__(self):
        if self._initialized:
            return
        try:
            self.client = Client()
            self.client.set_endpoint(settings.APPWRITE_ENDPOINT)
            self.client.set_project(settings.APPWRITE_PROJECT_ID)
            self.client.set_key(settings.APPWRITE_API_KEY)
            
            self.db = Databases(self.client)
            self.db_id = settings.APPWRITE_DATABASE_ID
            self._initialized = True
            print("[Appwrite] Initialized successfully")
        except Exception as e:
            print(f"[Appwrite] Init failed: {e}. Using local demo mode.")
            self.db = None
            self._initialized = True

        if not hasattr(self, "_mem_journals"):
            self._mem_journals = _demo_journals("demo_user_priya")
            self._mem_mood_logs = _demo_mood_logs("demo_user_priya")
            self._mem_mesh_nodes = {n["node_id"]: n for n in _demo_mesh_nodes("demo_user_priya")}
            self._mem_users = {}
            self._mem_support = []
            self._mem_coping = []

    def _safe_op(self, func):
        if self.db is None:
            return None
        try:
            return func()
        except AppwriteException as e:
            print(f"[Appwrite Error] {e}")
            return None

    # ── Users ──────────────────────────────────────────────────────────────────
    
    def get_user(self, user_id: str) -> Optional[dict]:
        def op():
            try:
                doc = self.db.get_document(self.db_id, "users", user_id)
                return doc
            except AppwriteException:
                return None
        return self._safe_op(op)

    def upsert_user(self, user_id: str, data: dict):
        def op():
            try:
                self.db.update_document(self.db_id, "users", user_id, data)
            except AppwriteException:
                self.db.create_document(self.db_id, "users", user_id, data)
        self._safe_op(op)

    def update_mesh_score(self, user_id: str, score: float):
        def op():
            data = {"mesh_score": score, "score_updated_at": datetime.now(timezone.utc).isoformat()}
            try:
                self.db.update_document(self.db_id, "users", user_id, data)
            except AppwriteException:
                pass
        self._safe_op(op)

    # ── Journals ───────────────────────────────────────────────────────────────

    def add_journal(self, user_id: str, journal: dict) -> str:
        def op():
            # Appwrite free plan: 7 attribute limit per collection.
            # Strip mira_response from the stored document; it's returned in-memory.
            db_doc = {k: v for k, v in journal.items() if k != "mira_response"}
            db_doc["timestamp"] = datetime.now(timezone.utc).isoformat()
            db_doc["user_id"] = user_id
            doc = self.db.create_document(self.db_id, "journals", ID.unique(), db_doc)
            return doc["$id"]
        result = self._safe_op(op)
        if result: return result

        journal["journal_id"] = f"demo_j_{int(datetime.now().timestamp())}"
        journal["timestamp"] = datetime.now(timezone.utc).isoformat()
        journal["user_id"] = user_id
        self._mem_journals.insert(0, journal)
        return journal["journal_id"]

    def get_journals(self, user_id: str, limit: int = 20) -> list[dict]:
        def op():
            res = self.db.list_documents(self.db_id, "journals", queries=[
                Query.equal("user_id", user_id),
                Query.order_desc("timestamp"),
                Query.limit(limit)
            ])
            return [{"journal_id": d["$id"], **d} for d in res["documents"]]
        return self._safe_op(op) or [j for j in self._mem_journals if j.get("user_id") == user_id][:limit]

    def get_journals_since(self, user_id: str, days: int = 7) -> list[dict]:
        def op():
            since = (datetime.now(timezone.utc) - timedelta(days=days)).isoformat()
            res = self.db.list_documents(self.db_id, "journals", queries=[
                Query.equal("user_id", user_id),
                Query.greater_than_equal("timestamp", since),
                Query.order_desc("timestamp")
            ])
            return [{"journal_id": d["$id"], **d} for d in res["documents"]]
        if self.db is None:
            return [j for j in self._mem_journals if j.get("user_id") == user_id]
        return self._safe_op(op)

    # ── Mood Logs ──────────────────────────────────────────────────────────────

    def add_mood_log(self, user_id: str, mood: dict) -> str:
        def op():
            mood["timestamp"] = datetime.now(timezone.utc).isoformat()
            mood["user_id"] = user_id
            doc = self.db.create_document(self.db_id, "mood_logs", ID.unique(), mood)
            return doc["$id"]
        result = self._safe_op(op)
        return result or f"mood_{user_id}_{int(datetime.now().timestamp())}"

    def get_mood_logs(self, user_id: str, days: int = 7) -> list[dict]:
        def op():
            since = (datetime.now(timezone.utc) - timedelta(days=days)).isoformat()
            res = self.db.list_documents(self.db_id, "mood_logs", queries=[
                Query.equal("user_id", user_id),
                Query.greater_than_equal("timestamp", since),
                Query.order_asc("timestamp")
            ])
            return [{"mood_id": d["$id"], **d} for d in res["documents"]]
        return self._safe_op(op) or _demo_mood_logs(user_id)

    # ── Mesh Nodes ─────────────────────────────────────────────────────────────

    def upsert_mesh_node(self, user_id: str, node: dict):
        def op():
            res = self.db.list_documents(self.db_id, "mesh_nodes", queries=[
                Query.equal("user_id", user_id),
                Query.equal("emotion", node["emotion"]),
                Query.equal("trigger", node["trigger"])
            ])
            
            if res["total"] > 0:
                existing = res["documents"][0]
                old_weight = existing.get("weight", 1.0)
                self.db.update_document(self.db_id, "mesh_nodes", existing["$id"], {
                    "weight": old_weight + node.get("weight", 0.5)
                })
            else:
                self.db.create_document(self.db_id, "mesh_nodes", ID.unique(), {
                    **node, 
                    "user_id": user_id, 
                    "timestamp": datetime.now(timezone.utc).isoformat()
                })
        self._safe_op(op)

    def get_mesh_nodes(self, user_id: str) -> list[dict]:
        def op():
            res = self.db.list_documents(self.db_id, "mesh_nodes", queries=[
                Query.equal("user_id", user_id)
            ])
            return [{"node_id": d["$id"], **d} for d in res["documents"]]
        return self._safe_op(op) or _demo_mesh_nodes(user_id)

    # ── Support Messages ───────────────────────────────────────────────────────

    def add_support_message(self, message: dict) -> str:
        def op():
            message["timestamp"] = datetime.now(timezone.utc).isoformat()
            doc = self.db.create_document(self.db_id, "support_messages", ID.unique(), message)
            return doc["$id"]
        result = self._safe_op(op)
        return result or f"msg_{int(datetime.now().timestamp())}"

    def get_support_messages(self, user_id: str) -> list[dict]:
        def op():
            sent_res = self.db.list_documents(self.db_id, "support_messages", queries=[Query.equal("sender", user_id)])
            recv_res = self.db.list_documents(self.db_id, "support_messages", queries=[Query.equal("receiver", user_id)])
            msgs = [{"message_id": d["$id"], **d} for d in sent_res["documents"] + recv_res["documents"]]
            return sorted(msgs, key=lambda m: m.get("timestamp", ""), reverse=True)
        return self._safe_op(op) or []

    # ── Coping Logs ────────────────────────────────────────────────────────────

    def add_coping_log(self, user_id: str, strategy: str):
        def op():
            self.db.create_document(self.db_id, "coping_logs", ID.unique(), {
                "user_id": user_id,
                "strategy": strategy,
                "timestamp": datetime.now(timezone.utc).isoformat()
            })
        self._safe_op(op)

    def get_coping_logs(self, user_id: str, days: int = 7) -> list[dict]:
        def op():
            since = (datetime.now(timezone.utc) - timedelta(days=days)).isoformat()
            res = self.db.list_documents(self.db_id, "coping_logs", queries=[
                Query.equal("user_id", user_id),
                Query.greater_than_equal("timestamp", since)
            ])
            return res["documents"]
        return self._safe_op(op) or []

# ── Demo data fallback ─────────────────────────────────────────────────────────

def _demo_journals(user_id: str) -> list[dict]:
    return [
        {"journal_id": "j1", "user_id": user_id, "text": "Today felt really overwhelming. Work deadlines piling up.", "emotion": "anxiety", "sentiment_score": -0.6, "intensity": 0.8, "triggers": ["work stress"], "mira_response": "I hear you — deadlines can feel crushing. 💜", "timestamp": "2026-03-07T10:00:00"},
        {"journal_id": "j2", "user_id": user_id, "text": "Had a breakthrough conversation with my friend. Feeling lighter.", "emotion": "joy", "sentiment_score": 0.7, "intensity": 0.6, "triggers": [], "mira_response": "That warmth from connection is so real. ✨", "timestamp": "2026-03-06T20:00:00"},
        {"journal_id": "j3", "user_id": user_id, "text": "Couldn't sleep again. Kept thinking about everything.", "emotion": "anxiety", "sentiment_score": -0.5, "intensity": 0.7, "triggers": ["poor sleep", "overthinking"], "mira_response": "Sleep struggles are hard. What would help you feel safe tonight? 🌿", "timestamp": "2026-03-05T23:00:00"},
    ]

def _demo_mood_logs(user_id: str) -> list[dict]:
    return [
        {"mood_id": "m1", "user_id": user_id, "mood": 2, "mood_label": "sad", "context": "rough Monday", "timestamp": "2026-03-03"},
        {"mood_id": "m2", "user_id": user_id, "mood": 3, "mood_label": "neutral", "context": "", "timestamp": "2026-03-04"},
        {"mood_id": "m3", "user_id": user_id, "mood": 3, "mood_label": "neutral", "context": "", "timestamp": "2026-03-05"},
        {"mood_id": "m4", "user_id": user_id, "mood": 4, "mood_label": "good", "context": "called a friend", "timestamp": "2026-03-06"},
        {"mood_id": "m5", "user_id": user_id, "mood": 4, "mood_label": "good", "context": "", "timestamp": "2026-03-07"},
    ]

def _demo_mesh_nodes(user_id: str) -> list[dict]:
    return [
        {"node_id": "n1", "user_id": user_id, "emotion": "anxiety", "trigger": "work stress", "weight": 3.0},
        {"node_id": "n2", "user_id": user_id, "emotion": "anxiety", "trigger": "poor sleep", "weight": 2.0},
        {"node_id": "n3", "user_id": user_id, "emotion": "joy", "trigger": "friendship", "weight": 2.0},
        {"node_id": "n4", "user_id": user_id, "emotion": "calm", "trigger": "exercise", "weight": 1.0},
        {"node_id": "n5", "user_id": user_id, "emotion": "sadness", "trigger": "overthinking", "weight": 1.5},
    ]
