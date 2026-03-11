import os
from dotenv import load_dotenv
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException
import time

load_dotenv()

client = Client()
client.set_endpoint(os.getenv("APPWRITE_ENDPOINT", "https://nyc.cloud.appwrite.io/v1"))
client.set_project(os.getenv("APPWRITE_PROJECT_ID"))
client.set_key(os.getenv("APPWRITE_API_KEY"))

databases = Databases(client)
db_id = os.getenv("APPWRITE_DATABASE_ID")

# All attributes for journals that may have been missed
MISSING_ATTRIBUTES = {
    "journals": [
        ("mira_response", "string", 10000),
        ("user_id", "string", 255),
        ("text", "string", 10000),
        ("emotion", "string", 255),
        ("sentiment_score", "float", None),
        ("intensity", "float", None),
        ("triggers", "string", 255, True),
        ("timestamp", "string", 255),  # store as string for simplicity
    ],
    "users": [
        ("user_id", "string", 255),
        ("name", "string", 255),
        ("support_circle", "string", 255, True),
        ("mesh_score", "float", None),
    ],
    "mood_logs": [
        ("user_id", "string", 255),
        ("mood", "integer", None),
        ("mood_label", "string", 255),
        ("context", "string", 10000),
        ("timestamp", "string", 255),
    ],
    "mesh_nodes": [
        ("user_id", "string", 255),
        ("emotion", "string", 255),
        ("trigger", "string", 1000),
        ("weight", "float", None),
        ("timestamp", "string", 255),
    ],
    "support_messages": [
        ("sender", "string", 255),
        ("receiver", "string", 255),
        ("message", "string", 10000),
        ("timestamp", "string", 255),
    ],
    "coping_logs": [
        ("user_id", "string", 255),
        ("strategy", "string", 1000),
        ("timestamp", "string", 255),
    ],
}

for coll_id, attrs in MISSING_ATTRIBUTES.items():
    print(f"\n--- Processing {coll_id} ---")
    for attr in attrs:
        key = attr[0]
        type_ = attr[1]
        size = attr[2] if len(attr) > 2 else None
        is_array = attr[3] if len(attr) > 3 else False
        
        try:
            if type_ == "string":
                databases.create_string_attribute(db_id, coll_id, key, size, required=False, array=is_array)
            elif type_ == "float":
                databases.create_float_attribute(db_id, coll_id, key, required=False, array=is_array)
            elif type_ == "integer":
                databases.create_integer_attribute(db_id, coll_id, key, required=False, array=is_array)
            print(f"  Added '{key}' to {coll_id}")
        except AppwriteException as e:
            if "already exists" in str(e.message).lower() or e.code == 409:
                print(f"  '{key}' already exists — OK")
            else:
                print(f"  ERROR adding '{key}': {e.message}")

print("\nAttribute sync complete. Waiting 3s for Appwrite to process...")
time.sleep(3)
print("Done!")
