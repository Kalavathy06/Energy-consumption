from fastapi import APIRouter

router = APIRouter()

@router.get("/alerts")
def get_alerts():
    return [
        {
            "customer": "ABC Factory",
            "site": "Chennai",
            "date": "2026-01-02",
            "deviation": "25%",
            "action": "Check machinery usage"
        }
    ]