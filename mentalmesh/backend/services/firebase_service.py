"""
MentalMesh — Firebase Service (IMPLEMENTED)
All Firestore CRUD operations for the MentalMesh backend.
Uses Firebase Admin SDK with service account or Application Default Credentials.
"""

import os
from datetime import datetime, timezone, timedelta
from typing import Optional
import firebase_admin
from firebase_admin import credentials, firestore
from config import settings


class FirebaseService:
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
            # Try service account file first, then Application Default Credentials
            sa_path = os.environ.get("FIREBASE_SERVICE_ACCOUNT_PATH", "serviceAccountKey.json")
            if os.path.exists(sa_path):
                cred = credentials.Certificate(sa_path)
                firebase_admin.initialize_app(cred)
            else:
                # Use project ID — App Default Credentials (firebase emulator / GCP)
                firebase_admin.initialize_app(options={"projectId": settings.FIREBASE_PROJECT_ID})
            self.db = firestore.client()
            self._initialized = True
            print("[Firebase] Initialized successfully")
        except ValueError:
            # Already initialized
            self.db = firestore.client()
            self._initialized = True
        except Exception as e:
            print(f"[Firebase] Init failed: {e}. Using local demo mode.")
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
        """Execute Firestore operation; return None if db unavailable."""
        if self.db is None:
            return None
        return func()

    # ── Users ──────────────────────────────────────────────────────────────────

    def get_user(self, user_id: str) -> Optional[dict]:
        def op():
            doc = self.db.collection("users").document(user_id).get()
            return doc.to_dict() if doc.exists else None
        return self._safe_op(op)

    def upsert_user(self, user_id: str, data: dict):
        def op():
            self.db.collection("users").document(user_id).set(data, merge=True)
        self._safe_op(op)

    def update_mesh_score(self, user_id: str, score: float):
        def op():
            self.db.collection("users").document(user_id).set(
                {"mesh_score": score, "score_updated_at": firestore.SERVER_TIMESTAMP},
                merge=True
            )
        self._safe_op(op)

    # ── Journals ───────────────────────────────────────────────────────────────

    def add_journal(self, user_id: str, journal: dict) -> str:
        def op():
            journal["timestamp"] = firestore.SERVER_TIMESTAMP
            journal["user_id"] = user_id
            ref = self.db.collection("journals").add(journal)
            return ref[1].id
        result = self._safe_op(op)
        if result:
            return result
        
        journal["journal_id"] = f"demo_j_{int(datetime.now().timestamp())}"
        journal["timestamp"] = datetime.now(timezone.utc).isoformat()
        journal["user_id"] = user_id
        self._mem_journals.insert(0, journal)
        return journal["journal_id"]

    def get_journals(self, user_id: str, limit: int = 20) -> list[dict]:
        def op():
            docs = (self.db.collection("journals")
                    .where("user_id", "==", user_id)
                    .order_by("timestamp", direction=firestore.Query.DESCENDING)
                    .limit(limit)
                    .stream())
            return [{"journal_id": d.id, **d.to_dict()} for d in docs]
        return self._safe_op(op) or [j for j in self._mem_journals if j.get("user_id") == user_id][:limit]

    def get_journals_since(self, user_id: str, days: int = 7) -> list[dict]:
        def op():
            since = datetime.now(timezone.utc) - timedelta(days=days)
            docs = (self.db.collection("journals")
                    .where("user_id", "==", user_id)
                    .where("timestamp", ">=", since)
                    .order_by("timestamp", direction=firestore.Query.DESCENDING)
                    .stream())
            return [{"journal_id": d.id, **d.to_dict()} for d in docs]
        if self.db is None:
            # Basic fallback for demo
            return [j for j in self._mem_journals if j.get("user_id") == user_id]
        return self._safe_op(op)

    # ── Mood Logs ──────────────────────────────────────────────────────────────

    def add_mood_log(self, user_id: str, mood: dict) -> str:
        def op():
            mood["timestamp"] = firestore.SERVER_TIMESTAMP
            mood["user_id"] = user_id
            ref = self.db.collection("mood_logs").add(mood)
            return ref[1].id
        result = self._safe_op(op)
        return result or f"mood_{user_id}_{int(datetime.now().timestamp())}"

    def get_mood_logs(self, user_id: str, days: int = 7) -> list[dict]:
        def op():
            since = datetime.now(timezone.utc) - timedelta(days=days)
            docs = (self.db.collection("mood_logs")
                    .where("user_id", "==", user_id)
                    .where("timestamp", ">=", since)
                    .order_by("timestamp")
                    .stream())
            return [{"mood_id": d.id, **d.to_dict()} for d in docs]
        return self._safe_op(op) or _demo_mood_logs(user_id)

    # ── Mesh Nodes ─────────────────────────────────────────────────────────────

    def upsert_mesh_node(self, user_id: str, node: dict):
        """Upsert by composite key: {user_id}_{emotion}_{trigger}"""
        def op():
            safe_trigger = node["trigger"].replace(" ", "_").lower()
            node_id = f"{user_id}_{node['emotion']}_{safe_trigger}"
            ref = self.db.collection("mesh_nodes").document(node_id)
            existing = ref.get()
            if existing.exists:
                old_weight = existing.to_dict().get("weight", 1.0)
                ref.update({"weight": old_weight + node.get("weight", 0.5)})
            else:
                ref.set({**node, "user_id": user_id, "node_id": node_id,
                         "timestamp": firestore.SERVER_TIMESTAMP})
        self._safe_op(op)

    def get_mesh_nodes(self, user_id: str) -> list[dict]:
        def op():
            docs = self.db.collection("mesh_nodes").where("user_id", "==", user_id).stream()
            return [{"node_id": d.id, **d.to_dict()} for d in docs]
        return self._safe_op(op) or _demo_mesh_nodes(user_id)

    # ── Support Messages ───────────────────────────────────────────────────────

    def add_support_message(self, message: dict) -> str:
        def op():
            message["timestamp"] = firestore.SERVER_TIMESTAMP
            ref = self.db.collection("support_messages").add(message)
            return ref[1].id
        result = self._safe_op(op)
        return result or f"msg_{int(datetime.now().timestamp())}"

    def get_support_messages(self, user_id: str) -> list[dict]:
        def op():
            sent = (self.db.collection("support_messages")
                    .where("sender", "==", user_id).stream())
            received = (self.db.collection("support_messages")
                        .where("receiver", "==", user_id).stream())
            msgs = [{"message_id": d.id, **d.to_dict()} for d in list(sent) + list(received)]
            return sorted(msgs, key=lambda m: m.get("timestamp", ""), reverse=True)
        return self._safe_op(op) or []

    # ── Coping Logs ────────────────────────────────────────────────────────────

    def add_coping_log(self, user_id: str, strategy: str):
        def op():
            self.db.collection("coping_logs").add({
                "user_id": user_id,
                "strategy": strategy,
                "timestamp": firestore.SERVER_TIMESTAMP,
            })
        self._safe_op(op)

    def get_coping_logs(self, user_id: str, days: int = 7) -> list[dict]:
        def op():
            since = datetime.now(timezone.utc) - timedelta(days=days)
            docs = (self.db.collection("coping_logs")
                    .where("user_id", "==", user_id)
                    .where("timestamp", ">=", since)
                    .stream())
            return [d.to_dict() for d in docs]
        return self._safe_op(op) or []


# ── Demo data fallback (when Firebase is unavailable) ──────────────────────────

def _demo_journals(user_id: str) -> list[dict]:
    """Demo Priya journal entries for hackathon presentation."""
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
