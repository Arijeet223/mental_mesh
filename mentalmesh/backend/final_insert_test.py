import os
from dotenv import load_dotenv
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException
from appwrite.id import ID
from appwrite.query import Query
import time

load_dotenv()

client = Client()
client.set_endpoint(os.getenv("APPWRITE_ENDPOINT", "https://nyc.cloud.appwrite.io/v1"))
client.set_project(os.getenv("APPWRITE_PROJECT_ID"))
client.set_key(os.getenv("APPWRITE_API_KEY"))

databases = Databases(client)
db_id = os.getenv("APPWRITE_DATABASE_ID")

# Add it now and show raw exception
print("Adding 'mira_response' attribute...")
try:
    result = databases.create_string_attribute(db_id, "journals", "mira_response", 10000, required=False)
    print(f"Added! Result: {result}")
except AppwriteException as e:
    if e.code == 409:
        print(f"Already exists: {e.message}")
    else:
        print(f"ERROR ({e.code}): {e.message}, type={e.type}")
        raise

# Wait until it's available
print("\nWaiting for 'mira_response' to become available...")
for i in range(15):
    time.sleep(2)
    res = databases.list_attributes(db_id, "journals")
    mira_attr = next((a for a in res["attributes"] if a["key"] == "mira_response"), None)
    if mira_attr:
        print(f"  Attempt {i+1}: status = {mira_attr['status']}")
        if mira_attr["status"] == "available":
            print("  READY!")
            break
    else:
        print(f"  Attempt {i+1}: not found yet")

# Try inserting
print("\nInserting test document...")
try:
    doc = databases.create_document(db_id, "journals", ID.unique(), {
        "user_id": "test_user_xyz",
        "text": "Random user input: is the database connected?",
        "emotion": "curiosity",
        "sentiment_score": 0.7,
        "intensity": 0.5,
        "triggers": ["testing"],
        "mira_response": "Yes! The database is now connected and storing data into Appwrite! ✅",
        "timestamp": "2026-03-11T11:22:00Z"
    })
    print(f"\n✅ SUCCESS! Document ID: {doc['$id']}")
    print(f"   Text: {doc['text']}")
    print(f"   Mira: {doc['mira_response']}")
    print("\nAppwrite integration is confirmed working end-to-end!")
except AppwriteException as e:
    print(f"\n❌ Insert error ({e.code}): {e.message}")
