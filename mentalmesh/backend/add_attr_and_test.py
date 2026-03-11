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

COLL_ID = "journals"
ATTR_KEY = "mira_response"

# Step 1: Add the missing attribute
print(f"Adding '{ATTR_KEY}' to '{COLL_ID}'...")
try:
    databases.create_string_attribute(db_id, COLL_ID, ATTR_KEY, 10000, required=False)
    print("Attribute added. Waiting for it to become active...")
except AppwriteException as e:
    if "already exists" in str(e.message).lower() or e.code == 409:
        print(f"'{ATTR_KEY}' already exists. Continuing...")
    else:
        print(f"Error: {e.message}")
        raise

# Step 2: Poll until the attribute is 'available'
for i in range(20):  # Try for up to 40 seconds
    time.sleep(2)
    attrs = databases.list_attributes(db_id, COLL_ID)
    attr = next((a for a in attrs["attributes"] if a["key"] == ATTR_KEY), None)
    if attr:
        print(f"Attempt {i+1}: status = {attr['status']}")
        if attr["status"] == "available":
            print("Attribute is now available!")
            break
    else:
        print(f"Attempt {i+1}: attribute not found yet...")
else:
    print("WARNING: Attribute did not become available in time!")

# Step 3: Insert a test document
print("\nInserting test document...")
try:
    doc = databases.create_document(db_id, COLL_ID, ID.unique(), {
        "user_id": "final_test_user",
        "text": "This is the final test to verify that Appwrite integration is working.",
        "emotion": "relief",
        "sentiment_score": 0.95,
        "intensity": 0.4,
        "triggers": ["successful_test"],
        "mira_response": "Everything is connected now! Appwrite integration is fully working. ✅",
    })
    print(f"SUCCESS! Document inserted with ID: {doc['$id']}")

    # Step 4: Read it back
    print("\nFetching document back...")
    res = databases.list_documents(db_id, COLL_ID, queries=[
        Query.equal("user_id", "final_test_user")
    ])
    print(f"SUCCESS! Found {res['total']} documents:")
    for d in res["documents"]:
        print(f"  Journal ID: {d['$id']}")
        print(f"  Text:       {d['text']}")
        print(f"  Mira says:  {d['mira_response']}")
except AppwriteException as e:
    print(f"ERROR: {e.message}")
