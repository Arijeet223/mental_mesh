import os
from dotenv import load_dotenv
from services.appwrite_service import AppwriteService
import traceback
from appwrite.exception import AppwriteException

load_dotenv()

with open("test_results.txt", "w", encoding="utf-8") as f:
    f.write("--- Testing AppwriteService Implementation ---\n")
    try:
        service = AppwriteService()

        user_id = "test_user_123"

        # 1. Test User Upsert
        f.write("\n1. Testing User Upsert...\n")
        service.upsert_user(user_id, {
            "user_id": user_id, 
            "name": "Test User",
            "support_circle": ["friend_1", "therapist"]
        })
        f.write(f"Upserted user {user_id}\n")
        user = service.get_user(user_id)
        f.write(f"Retrieved user: {user.get('name')} with support circle {user.get('support_circle')}\n")

        # 2. Test Journal Insertion
        f.write("\n2. Testing Journal Insertion...\n")
        journal_data = {
            "text": "This is a random test input from the user to verify database storage.",
            "emotion": "curiosity",
            "sentiment_score": 0.8,
            "intensity": 0.5,
            "triggers": ["testing", "development"],
            "mira_response": "I see you're testing the system! Everything is working perfectly. ✨"
        }

        journal_id = service.add_journal(user_id, journal_data)
        f.write(f"Inserted journal successfully. ID: {journal_id}\n")

        # 3. Test Journal Retrieval
        f.write("\n3. Testing Journal Retrieval...\n")
        journals = service.get_journals(user_id, limit=5)
        f.write(f"Retrieved {len(journals)} journals for user {user_id}.\n")
        for j in journals:
            f.write(f" - [{j.get('timestamp')}] ID: {j.get('journal_id')} | Emotion: {j.get('emotion')}\n")
            f.write(f"   Text: {j.get('text')}\n")

        f.write("\nAppwrite database test complete!\n")
    except AppwriteException as e:
        f.write(f"\nAppwriteException: {e.message}\n")
        traceback.print_exc(file=f)
    except Exception as e:
        f.write(f"\nException: {str(e)}\n")
        traceback.print_exc(file=f)
