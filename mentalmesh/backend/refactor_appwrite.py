import os

files = [
    "main.py",
    "routes/mood_routes.py",
    "agents/coping_agent.py",
    "agents/insight_generator.py",
    "agents/mesh_builder.py",
    "agents/mesh_score.py",
    "routes/support_routes.py",
    "routes/mesh_routes.py",
    "routes/journal_routes.py"
]

for f in files:
    path = os.path.join("d:/hackjklu/mentalmesh/backend", f)
    with open(path, "r", encoding="utf-8") as file:
        content = file.read()
    
    content = content.replace("services.firebase_service", "services.appwrite_service")
    content = content.replace("FirebaseService", "AppwriteService")
    
    with open(path, "w", encoding="utf-8") as file:
        file.write(content)

print("Refactoring complete.")
