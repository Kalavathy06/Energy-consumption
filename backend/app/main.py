from fastapi import FastAPI
from routes import upload

app = FastAPI(
    title="Commercial Energy Consumption Analytics & Anomaly Alerts",
    description="API for energy data ingestion, analytics, anomaly detection, and alerting."
)

app.include_router(upload.router, prefix="/upload", tags=["Upload"])

@app.get("/")
def read_root():
    return {"message": "Welcome to the Commercial Energy Analytics API"}