import os
from dotenv import load_dotenv
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException
from appwrite.id import ID
from appwrite.query import Query
from datetime import datetime, timezone

load_dotenv()

client = Client()
client.set_endpoint(os.getenv("APPWRITE_ENDPOINT", "https://nyc.cloud.appwrite.io/v1"))
client.set_project(os.getenv("APPWRITE_PROJECT_ID"))
client.set_key(os.getenv("APPWRITE_API_KEY"))

db = Databases(client)
db_id = os.getenv("APPWRITE_DATABASE_ID")

with open("raw_test_results.txt", "w", encoding="utf-8") as f:
    # Direct insert
    f.write("=== Direct Appwrite Insert Test ===\n\n")
    try:
        doc = db.create_document(db_id, "journals", ID.unique(), {
            "user_id": "direct_test_user",
            "text": "Direct Appwrite test journal entry.",
            "emotion": "happy",
            "sentiment_score": 0.9,
            "intensity": 0.7,
            "triggers": ["testing"],
            "mira_response": "Test response",
            "timestamp": datetime.now(timezone.utc).isoformat()
        })
        f.write(f"INSERT SUCCESS! Document ID: {doc['$id']}\n")
        
        # Get it back
        f.write("\n=== Direct Appwrite Fetch Test ===\n\n")
        res = db.list_documents(db_id, "journals", queries=[
            Query.equal("user_id", "direct_test_user")
        ])
        f.write(f"FETCH SUCCESS! Found {res['total']} documents:\n")
        for d in res["documents"]:
            f.write(f"  - ID: {d['$id']} | Text: {d['text']}\n")
    except AppwriteException as e:
        f.write(f"\nAPPWRITE ERROR!\n")
        f.write(f"Message: {e.message}\n")
        f.write(f"Code: {e.code}\n")
        f.write(f"Type: {e.type}\n")
    except Exception as e:
        f.write(f"\nERROR: {str(e)}\n")
        import traceback
        traceback.print_exc(file=f)
