import os
from dotenv import load_dotenv
from services.appwrite_service import AppwriteService

load_dotenv()

print("--- Testing AppwriteService Implementation ---")
service = AppwriteService()

user_id = "test_user_123"

# 1. Test User Upsert
print("\n1. Testing User Upsert...")
service.upsert_user(user_id, {
    "user_id": user_id, 
    "name": "Test User",
    "support_circle": ["friend_1", "therapist"]
})
print(f"Upserted user {user_id}")
user = service.get_user(user_id)
print(f"Retrieved user: {user.get('name')} with support circle {user.get('support_circle')}")

# 2. Test Journal Insertion
print("\n2. Testing Journal Insertion...")
journal_data = {
    "text": "This is a random test input from the user to verify database storage.",
    "emotion": "curiosity",
    "sentiment_score": 0.8,
    "intensity": 0.5,
    "triggers": ["testing", "development"],
    "mira_response": "I see you're testing the system! Everything is working perfectly. ✨"
}

journal_id = service.add_journal(user_id, journal_data)
print(f"Inserted journal successfully. ID: {journal_id}")

# 3. Test Journal Retrieval
print("\n3. Testing Journal Retrieval...")
journals = service.get_journals(user_id, limit=5)
print(f"Retrieved {len(journals)} journals for user {user_id}.")
for j in journals:
    print(f" - [{j.get('timestamp')}] ID: {j.get('journal_id')} | Emotion: {j.get('emotion')}")
    print(f"   Text: {j.get('text')}")

print("\nAppwrite database test complete!")
