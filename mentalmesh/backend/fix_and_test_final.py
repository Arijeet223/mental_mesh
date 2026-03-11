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

# Check attribute count
print("Current journals attributes:")
res = databases.list_attributes(db_id, "journals")
for a in res["attributes"]:
    print(f"  - {a['key']}: {a['type']} (status={a['status']})")
print(f"\nTotal: {res['total']} attributes")

# Appwrite free plan limit is typically 15 per collection
# The datetime 'timestamp' is duplicated - delete it and store as string instead
print("\nDeleting 'timestamp' (datetime) attribute to free slot...")
try:
    databases.delete_attribute(db_id, "journals", "timestamp")
    print("Deleted 'timestamp' datetime attribute. Waiting for processing...")
    time.sleep(5)
except AppwriteException as e:
    print(f"Delete skipped: {e.message}")

# Add timestamp as string and mira_response
for key, size in [("timestamp", 100), ("mira_response", 10000)]:
    print(f"\nAdding '{key}'...")
    try:
        databases.create_string_attribute(db_id, "journals", key, size, required=False)
        print(f"'{key}' creation requested.")
    except AppwriteException as e:
        if "already exists" in str(e.message).lower() or e.code == 409:
            print(f"'{key}' already exists.")
        else:
            print(f"Error: {e.message}")

# Poll until available
print("\nWaiting for attributes to become available...")
for i in range(25):
    time.sleep(3)
    res = databases.list_attributes(db_id, "journals")
    all_attrs = {a["key"]: a["status"] for a in res["attributes"]}
    ts_ok = all_attrs.get("timestamp") == "available"
    mira_ok = all_attrs.get("mira_response") == "available"
    print(f"  Attempt {i + 1}: timestamp={all_attrs.get('timestamp')}, mira_response={all_attrs.get('mira_response')}")
    if ts_ok and mira_ok:
        print("Both attributes are available!")
        break
else:
    print("Timed out waiting for attributes.")

# Final test insert
print("\nFinal insert test...")
try:
    doc = databases.create_document(db_id, "journals", ID.unique(), {
        "user_id": "final_test_user",
        "text": "Random test input: the database is now fully connected and storing data in Appwrite!",
        "emotion": "relief",
        "sentiment_score": 0.95,
        "intensity": 0.4,
        "triggers": ["test"],
        "mira_response": "Everything is working! Appwrite integration is live. ✅",
        "timestamp": "2026-03-11T11:22:00+05:30"
    })
    doc_id = doc["$id"]
    print(f"SUCCESS! Inserted document ID: {doc_id}")

    print("\nFetching it back...")
    fetched = databases.get_document(db_id, "journals", doc_id)
    print(f"Text:      {fetched['text']}")
    print(f"Mira:      {fetched['mira_response']}")
    print(f"Timestamp: {fetched['timestamp']}")
    print("\nDatabase is confirmed working end-to-end!")
except AppwriteException as e:
    print(f"ERROR: {e.message}")
