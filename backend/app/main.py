from fastapi import FastAPI
from app.routes import upload, dashboard, anomaly, manager

app = FastAPI()

app.include_router(upload.router)
app.include_router(dashboard.router)
app.include_router(manager.router)