"""
MentalMesh — User Model
"""
from pydantic import BaseModel
from typing import Optional, List


class UserModel(BaseModel):
    """
    TODO:
    - Add Firebase UID field
    - Add notification token for FCM
    - Add onboarding_completed flag
    """
    user_id: str
    name: str
    mesh_score: float = 0.0
    support_circle: List[str] = []  # list of user_ids


class UserResponse(BaseModel):
    user_id: str
    name: str
    mesh_score: float
    support_circle: List[str]
