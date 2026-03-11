import os
import time
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException
from dotenv import load_dotenv

load_dotenv()

client = Client()
client.set_endpoint(os.getenv("APPWRITE_ENDPOINT", "https://cloud.appwrite.io/v1"))
client.set_project(os.getenv("APPWRITE_PROJECT_ID"))
client.set_key(os.getenv("APPWRITE_API_KEY"))

databases = Databases(client)
db_id = os.getenv("APPWRITE_DATABASE_ID")

COLLECTIONS = {
    "users": [
        ("user_id", "string", 255),
        ("name", "string", 255),
        ("support_circle", "string", 255, True), # array
        ("mesh_score", "float", None),
        ("score_updated_at", "datetime", None)
    ],
    "journals": [
        ("user_id", "string", 255),
        ("text", "string", 10000),
        ("emotion", "string", 255),
        ("sentiment_score", "float", None),
        ("intensity", "float", None),
        ("triggers", "string", 255, True), # array
        ("mira_response", "string", 10000),
        ("timestamp", "datetime", None)
    ],
    "mood_logs": [
        ("user_id", "string", 255),
        ("mood", "integer", None),
        ("mood_label", "string", 255),
        ("context", "string", 10000),
        ("timestamp", "datetime", None)
    ],
    "mesh_nodes": [
        ("user_id", "string", 255),
        ("emotion", "string", 255),
        ("trigger", "string", 1000),
        ("weight", "float", None),
        ("timestamp", "datetime", None)
    ],
    "support_messages": [
        ("sender", "string", 255),
        ("receiver", "string", 255),
        ("message", "string", 10000),
        ("timestamp", "datetime", None)
    ],
    "coping_logs": [
        ("user_id", "string", 255),
        ("strategy", "string", 1000),
        ("timestamp", "datetime", None)
    ]
}

def setup():
    try:
        databases.get(db_id)
        print(f"Database {db_id} exists.")
    except AppwriteException:
        print(f"Creating database {db_id}...")
        databases.create(db_id, "MentalMesh")

    for coll_id, attrs in COLLECTIONS.items():
        try:
            databases.get_collection(db_id, coll_id)
            print(f"Collection {coll_id} exists.")
        except AppwriteException:
            print(f"Creating collection {coll_id}...")
            databases.create_collection(db_id, coll_id, coll_id.capitalize())
        
        # create attributes
        for attr in attrs:
            key = attr[0]
            type_ = attr[1]
            size = attr[2]
            is_array = attr[3] if len(attr) > 3 else False
            
            try:
                if type_ == "string":
                    databases.create_string_attribute(db_id, coll_id, key, size, required=False, array=is_array)
                elif type_ == "float":
                    databases.create_float_attribute(db_id, coll_id, key, required=False, array=is_array)
                elif type_ == "integer":
                    databases.create_integer_attribute(db_id, coll_id, key, required=False, array=is_array)
                elif type_ == "datetime":
                    databases.create_datetime_attribute(db_id, coll_id, key, required=False, array=is_array)
                print(f"  Attempted adding attribute {key} to {coll_id}")
            except AppwriteException as e:
                pass # Probably already exists

    print("Appwrite database structure initialization finished!")

if __name__ == "__main__":
    setup()
