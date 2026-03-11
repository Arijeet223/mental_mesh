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

# Check journals attribute status
with open("attr_status.txt", "w", encoding="utf-8") as f:
    for coll_id in ["journals", "users", "mood_logs"]:
        f.write(f"\n=== {coll_id} attributes ===\n")
        try:
            res = databases.list_attributes(db_id, coll_id)
            for a in res["attributes"]:
                f.write(f"  - {a.get('key')}: type={a.get('type')}, status={a.get('status')}, array={a.get('array')}\n")
        except AppwriteException as e:
            f.write(f"  ERROR: {e.message}\n")
