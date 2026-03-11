"""
MentalMesh — Mesh Builder Agent (IMPLEMENTED)
Converts emotions and triggers into a D3.js-compatible force graph.
"""
from services.appwrite_service import AppwriteService

# Emotion node colors for D3 rendering
EMOTION_COLORS = {
    "anxiety": "#ff6b6b",
    "sadness": "#74b9ff",
    "anger": "#fd79a8",
    "fear": "#a29bfe",
    "joy": "#55efc4",
    "calm": "#00cec9",
    "disgust": "#fdcb6e",
    "surprise": "#ffeaa7",
    "neutral": "#b2bec3",
}

TRIGGER_COLOR = "#00c9a7"


class MeshBuilderAgent:
    def __init__(self):
        self.fb = AppwriteService()

    def build(self, user_id: str, emotion: str, triggers: list[dict], sentiment_score: float = 0.0) -> dict:
        """
        Persist emotion node + trigger nodes to Firestore and return D3 graph.
        """
        # Emotion node weight based on absolute sentiment intensity
        emotion_weight = max(1.0, abs(sentiment_score) * 5)

        # Upsert emotion node
        self.fb.upsert_mesh_node(user_id, {
            "emotion": emotion,
            "trigger": "__emotion_node__",
            "weight": emotion_weight,
        })

        # Upsert trigger nodes and create relationships
        for t in triggers:
            self.fb.upsert_mesh_node(user_id, {
                "emotion": emotion,
                "trigger": t["trigger"],
                "weight": t.get("weight", 0.5),
            })

        return self.get_mesh(user_id)

    def get_mesh(self, user_id: str) -> dict:
        """
        Build D3-compatible {nodes, links} from Firestore mesh_nodes.
        """
        raw_nodes = self.fb.get_mesh_nodes(user_id)

        # Deduplicate: one node per unique emotion, one per unique trigger
        emotion_nodes = {}
        trigger_nodes = {}
        links = []

        for n in raw_nodes:
            emotion = n.get("emotion", "neutral")
            trigger = n.get("trigger", "")
            weight = n.get("weight", 1.0)

            # Build emotion node
            if emotion not in emotion_nodes:
                emotion_nodes[emotion] = {
                    "id": f"emotion_{emotion}",
                    "label": emotion.capitalize(),
                    "type": "emotion",
                    "weight": weight,
                    "color": EMOTION_COLORS.get(emotion, "#b2bec3"),
                }
            else:
                emotion_nodes[emotion]["weight"] = max(emotion_nodes[emotion]["weight"], weight)

            # Build trigger node (skip internal __emotion_node__ placeholders)
            if trigger and trigger != "__emotion_node__":
                if trigger not in trigger_nodes:
                    trigger_nodes[trigger] = {
                        "id": f"trigger_{trigger.replace(' ', '_')}",
                        "label": trigger.title(),
                        "type": "trigger",
                        "weight": weight,
                        "color": TRIGGER_COLOR,
                    }
                else:
                    trigger_nodes[trigger]["weight"] += weight

                # Link: trigger → emotion
                links.append({
                    "source": f"trigger_{trigger.replace(' ', '_')}",
                    "target": f"emotion_{emotion}",
                    "value": weight,
                })

        nodes = list(emotion_nodes.values()) + list(trigger_nodes.values())

        # Deduplicate links
        seen = set()
        unique_links = []
        for l in links:
            key = (l["source"], l["target"])
            if key not in seen:
                seen.add(key)
                unique_links.append(l)

        return {"nodes": nodes, "links": unique_links}
