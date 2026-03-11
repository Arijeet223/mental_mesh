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

with open("final_attr_check.txt", "w", encoding="utf-8") as f:
    res = databases.list_attributes(db_id, "journals")
    f.write(f"Total attributes: {res['total']}\n\n")
    for a in res["attributes"]:
        f.write(f"- key={a['key']}, type={a['type']}, status={a['status']}, array={a.get('array', False)}\n")
