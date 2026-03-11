"""
MentalMesh — Groq AI Service (IMPLEMENTED)
All LLM interactions using the Groq OpenAI-compatible endpoint.
"""

import json
import re
from openai import OpenAI
from config import settings

MIRA_SYSTEM_PROMPT = """You are Mira, an empathetic emotional support AI companion.

Your rules:
- NEVER diagnose or treat medical conditions
- NEVER give medical advice of any kind
- Respond warmly, with genuine compassion and care
- Always validate the person's feelings first
- Ask exactly ONE reflective question to gently guide introspection
- Use short, supportive sentences — max 3-4 sentences total
- Use first person ("I hear you", "I'm here")
- Occasionally use a warm emoji (💜, 🌿, ✨) — never overdo it"""

EMOTION_SYSTEM_PROMPT = """You are an emotion analysis model. Analyze the given journal text.
Return ONLY valid JSON with these exact fields (no markdown, no explanation):
{
  "emotion": "<primary emotion: joy|sadness|anger|anxiety|fear|disgust|surprise|neutral>",
  "sentiment_score": <float between -1.0 (very negative) and 1.0 (very positive)>,
  "intensity": <float between 0.0 (low) and 1.0 (high)>
}"""

TRIGGER_SYSTEM_PROMPT = """You are an emotional trigger extraction model.
Analyze the journal text and identify emotional triggers.
Return ONLY valid JSON array (no markdown, no explanation):
[
  {"trigger": "<trigger phrase>", "category": "<work|family|health|finance|relationship|sleep|other>", "weight": <float 0.0-1.0>}
]
Limit to maximum 5 triggers. If no clear triggers, return []."""


def get_groq_client() -> OpenAI:
    """Return OpenAI client pointed at Groq endpoint."""
    return OpenAI(
        api_key=settings.GROQ_API_KEY,
        base_url="https://api.groq.com/openai/v1",
    )


def analyze_emotion(text: str) -> dict:
    """
    Analyze journal text and return emotion, sentiment_score, intensity.
    Returns: {emotion: str, sentiment_score: float, intensity: float}
    """
    client = get_groq_client()
    try:
        response = client.chat.completions.create(
            model=settings.MIRA_MODEL,
            messages=[
                {"role": "system", "content": EMOTION_SYSTEM_PROMPT},
                {"role": "user", "content": f"Journal entry:\n{text}"},
            ],
            temperature=0.1,
            max_tokens=150,
        )
        raw = response.choices[0].message.content.strip()
        # Strip markdown code fences if present
        raw = re.sub(r"```(?:json)?", "", raw).strip()
        result = json.loads(raw)
        # Validate and clamp
        return {
            "emotion": result.get("emotion", "neutral"),
            "sentiment_score": max(-1.0, min(1.0, float(result.get("sentiment_score", 0.0)))),
            "intensity": max(0.0, min(1.0, float(result.get("intensity", 0.5)))),
        }
    except Exception as e:
        print(f"[analyze_emotion] Error: {e}")
        return {"emotion": "neutral", "sentiment_score": 0.0, "intensity": 0.5}


def extract_triggers(text: str) -> list[dict]:
    """
    Extract emotional triggers from journal text.
    Returns: [{trigger: str, category: str, weight: float}]
    """
    client = get_groq_client()
    try:
        response = client.chat.completions.create(
            model=settings.MIRA_MODEL,
            messages=[
                {"role": "system", "content": TRIGGER_SYSTEM_PROMPT},
                {"role": "user", "content": f"Journal entry:\n{text}"},
            ],
            temperature=0.1,
            max_tokens=400,
        )
        raw = response.choices[0].message.content.strip()
        raw = re.sub(r"```(?:json)?", "", raw).strip()
        triggers = json.loads(raw)
        if not isinstance(triggers, list):
            return []
        return [
            {
                "trigger": t.get("trigger", ""),
                "category": t.get("category", "other"),
                "weight": max(0.0, min(1.0, float(t.get("weight", 0.5)))),
            }
            for t in triggers if t.get("trigger")
        ]
    except Exception as e:
        print(f"[extract_triggers] Error: {e}")
        return []


def chat_with_mira(user_message: str, history: list[dict] = None) -> str:
    """
    Generate Mira's empathetic response to a journal entry or message.
    history: optional list of {role, content} dicts for context
    Returns: Mira's reply string
    """
    client = get_groq_client()
    messages = [{"role": "system", "content": MIRA_SYSTEM_PROMPT}]
    if history:
        messages.extend(history[-6:])  # last 3 exchanges for context
    messages.append({"role": "user", "content": user_message})

    try:
        response = client.chat.completions.create(
            model=settings.MIRA_MODEL,
            messages=messages,
            temperature=0.85,
            max_tokens=300,
        )
        return response.choices[0].message.content.strip()
    except Exception as e:
        print(f"[chat_with_mira] Error: {e}")
        return "I'm here with you. It takes courage to share. What would feel most supportive right now? 💜"


def generate_weekly_summary(journals: list[dict], mood_logs: list[dict]) -> dict:
    """
    Generate a weekly emotional insight from aggregated data.
    Returns: {summary, dominant_emotion, trend, recommendations}
    """
    client = get_groq_client()

    # Build context string
    journal_texts = "\n".join([f"- {j.get('emotion', 'neutral')}: {j.get('text', '')[:100]}" for j in journals[-7:]])
    mood_values = [m.get("mood", 3) for m in mood_logs[-7:]]
    avg_mood = sum(mood_values) / len(mood_values) if mood_values else 3
    trend = "improving" if len(mood_values) >= 2 and mood_values[-1] > mood_values[0] else \
            "declining" if len(mood_values) >= 2 and mood_values[-1] < mood_values[0] else "stable"

    emotions = [j.get("emotion", "neutral") for j in journals[-7:]]
    dominant = max(set(emotions), key=emotions.count) if emotions else "neutral"

    prompt = f"""Create an empathetic weekly insight for a user.
Data summary:
- Average mood this week: {avg_mood:.1f}/5
- Mood trend: {trend}
- Dominant emotion: {dominant}
- Journal highlights:
{journal_texts}

Return ONLY valid JSON:
{{
  "summary": "<2-3 warm, personalized sentences about their week>",
  "dominant_emotion": "{dominant}",
  "trend": "{trend}",
  "recommendations": ["<action 1>", "<action 2>", "<action 3>"]
}}"""

    try:
        response = client.chat.completions.create(
            model=settings.MIRA_MODEL,
            messages=[
                {"role": "system", "content": MIRA_SYSTEM_PROMPT},
                {"role": "user", "content": prompt},
            ],
            temperature=0.7,
            max_tokens=400,
        )
        raw = response.choices[0].message.content.strip()
        raw = re.sub(r"```(?:json)?", "", raw).strip()
        return json.loads(raw)
    except Exception as e:
        print(f"[generate_weekly_summary] Error: {e}")
        return {
            "summary": "You've shown up for yourself this week. That matters. 💜",
            "dominant_emotion": dominant,
            "trend": trend,
            "recommendations": ["Journal daily", "Try the breathing exercise", "Reach out to your support circle"],
        }
