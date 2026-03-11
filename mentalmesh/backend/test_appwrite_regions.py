import os
from appwrite.client import Client
from appwrite.services.databases import Databases
from appwrite.exception import AppwriteException

API_KEY = "standard_a0dcb8b456a60201101d7207aa02aff2bc5624caf10c79f7c91f03b4149e3780c2636819ec5b9895b04c5a6c6c8b4e2ce19922d839aa623c9a9b31fc7fdcd2cda3726add2c6a21e283a793ebcbd6c1da8792cb882633d07251610181430a98ad3f45dcedeff37c92a943870594dc7fd06dde7e6883075cc40133f511f956e9c3"
DB_ID = "69afa4da000f28d27066"

TEST_ENDPOINTS = [
    "https://cloud.appwrite.io/v1",
    "https://nyc.cloud.appwrite.io/v1",
    "https://nyc1.cloud.appwrite.io/v1",
    "https://ny.cloud.appwrite.io/v1"
]
TEST_PROJECT_IDS = [
    "69afa4b1002be807660c", 
    "nyc-69afa4b1002be807660c"
]

with open("debug_region.txt", "w", encoding="utf-8") as file:
    for ep in TEST_ENDPOINTS:
        for pid in TEST_PROJECT_IDS:
            file.write(f"\n--- Testing Endpoint: {ep} | Project ID: {pid} ---\n")
            client = Client()
            client.set_endpoint(ep)
            client.set_project(pid)
            client.set_key(API_KEY)
            
            db = Databases(client)
            try:
                res = db.list(queries=[])
                file.write(f"SUCCESS! -> Endpoint: {ep}, Project: {pid}\n")
                file.write(f"Response: {res}\n")
            except AppwriteException as e:
                file.write(f"Failed: {e.message}\n")
