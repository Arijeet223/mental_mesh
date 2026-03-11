import os
from dotenv import load_dotenv
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException

load_dotenv()

client = Client()
client.set_endpoint(os.getenv("APPWRITE_ENDPOINT", "https://nyc.cloud.appwrite.io/v1"))
client.set_project(os.getenv("APPWRITE_PROJECT_ID"))
client.set_key(os.getenv("APPWRITE_API_KEY"))

databases = Databases(client)
db_id = os.getenv("APPWRITE_DATABASE_ID")

# Indexes needed for querying: user_id on each collection
COLLECTION_INDEXES = {
    "journals": "user_id",
    "mood_logs": "user_id",
    "mesh_nodes": "user_id",
    "support_messages": "sender",
    "coping_logs": "user_id"
}

for coll_id, attr in COLLECTION_INDEXES.items():
    try:
        databases.create_index(
            db_id,
            coll_id,
            key=f"{attr}_idx",
            type="key",
            attributes=[attr]
        )
        print(f"Created index on {coll_id}.{attr}")
    except AppwriteException as e:
        print(f"Index on {coll_id}.{attr} skipped: {e.message}")

print("\nIndex creation complete!")
