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

# Step 0: Check current state
print("Step 0: Listing current journals attributes...")
res = databases.list_attributes(db_id, "journals")
for a in res["attributes"]:
    print(f"  - {a['key']}: type={a['type']}, status={a['status']}")

print(f"\nTotal: {res['total']} attributes")

# Step 1: Delete the journals collection
print("\nStep 1: Deleting 'journals' collection...")
try:
    databases.delete_collection(db_id, "journals")
    print("Collection deleted. Waiting 5s...")
    time.sleep(5)
except AppwriteException as e:
    print(f"Error deleting: {e.message}")

# Step 2: Recreate it
print("\nStep 2: Recreating 'journals' collection...")
try:
    databases.create_collection(db_id, "journals", "Journals")
    print("Created. Waiting 3s...")
    time.sleep(3)
except AppwriteException as e:
    print(f"Error creating: {e.message}")

# Step 3: Add all attributes one by one
ATTRS = [
    ("user_id", "string", 255, False),
    ("text", "string", 10000, False),
    ("emotion", "string", 255, False),
    ("sentiment_score", "float", None, False),
    ("intensity", "float", None, False),
    ("triggers", "string", 255, True),
    ("mira_response", "string", 10000, False),
    ("timestamp", "string", 100, False),
]

print("\nStep 3: Adding attributes...")
for key, type_, size, is_array in ATTRS:
    try:
        if type_ == "string":
            databases.create_string_attribute(db_id, "journals", key, size, required=False, array=is_array)
        elif type_ == "float":
            databases.create_float_attribute(db_id, "journals", key, required=False)
        print(f"  Added '{key}'")
        time.sleep(1)
    except AppwriteException as e:
        print(f"  Error adding '{key}': {e.message}")

# Step 4: Poll until all available
print("\nStep 4: Polling until all attributes are available...")
for i in range(30):
    time.sleep(2)
    res = databases.list_attributes(db_id, "journals")
    statuses = {a["key"]: a["status"] for a in res["attributes"]}
    all_ready = all(v == "available" for v in statuses.values())
    print(f"  Attempt {i+1}: {statuses}")
    if all_ready and "mira_response" in statuses:
        print("\nAll attributes available!")
        break
else:
    print("Timed out!")

# Step 5: Create index
print("\nStep 5: Creating user_id index...")
try:
    databases.create_index(db_id, "journals", "user_id_idx", type="key", attributes=["user_id"])
    print("Index created. Waiting 3s...")
    time.sleep(3)
except AppwriteException as e:
    print(f"Index error: {e.message}")

# Step 6: Final test insert
print("\nStep 6: Final test insert...")
try:
    doc = databases.create_document(db_id, "journals", ID.unique(), {
        "user_id": "test_user_final",
        "text": "Random test input: Appwrite database is fully connected and storing data! 🎉",
        "emotion": "joy",
        "sentiment_score": 0.99,
        "intensity": 0.8,
        "triggers": ["hackathon", "success"],
        "mira_response": "The database is connected and you did it! 💜",
        "timestamp": "2026-03-11T11:22:00Z"
    })
    print(f"✅ SUCCESS! Inserted document: {doc['$id']}")

    res = databases.list_documents(db_id, "journals", queries=[
        Query.equal("user_id", "test_user_final")
    ])
    print(f"✅ FETCH SUCCESS! Found {res['total']} document(s).")
    for d in res["documents"]:
        print(f"   Text:  {d['text']}")
        print(f"   Mira:  {d['mira_response']}")
except AppwriteException as e:
    print(f"❌ ERROR: {e.message}")
