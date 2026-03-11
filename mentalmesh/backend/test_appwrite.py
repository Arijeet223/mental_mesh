import os
import traceback
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException
from dotenv import load_dotenv

load_dotenv()
client = Client()
client.set_endpoint(os.getenv('APPWRITE_ENDPOINT'))
client.set_project(os.getenv('APPWRITE_PROJECT_ID'))
client.set_key(os.getenv('APPWRITE_API_KEY'))
db = Databases(client)
db_id = os.getenv('APPWRITE_DATABASE_ID')

try:
    print(db.list_collections(db_id))
except AppwriteException as e:
    print("----- APPWRITE ERROR -----")
    print(str(e))
    print("e.message =", getattr(e, "message", "No message attribute"))
    print("e.code =", getattr(e, "code", "No code attribute"))
    print("e.type =", getattr(e, "type", "No type attribute"))
