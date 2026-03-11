"""
MentalMesh — Mesh Node Model
"""
from pydantic import BaseModel
from typing import Optional, List


class MeshNode(BaseModel):
    """
    TODO:
    - Add color/shape metadata for D3 rendering
    - Add timestamp for temporal filtering
    """
    node_id: str
    user_id: str
    emotion: str
    trigger: str
    weight: float = 1.0


class GraphData(BaseModel):
    """D3.js-compatible graph structure"""
    nodes: List[dict]  # [{id, label, type, weight, color}]
    links: List[dict]  # [{source, target, value}]
