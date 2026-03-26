from fastapi import APIRouter
import pandas as pd

router = APIRouter()

@router.get("/dashboard")
def get_dashboard():
    # dummy data (replace with DB later)
    data = [
        {"date": "2026-01-01", "kwh": 120},
        {"date": "2026-01-02", "kwh": 150}
    ]
    return data