from fastapi import APIRouter, UploadFile
import pandas as pd

router = APIRouter()

@router.post("/upload")
async def upload_file(file: UploadFile):
    df = pd.read_csv(file.file)

    # Ensure columns exist
    df.columns = ["timestamp", "kwh"]

    df["timestamp"] = pd.to_datetime(df["timestamp"])

    return {
        "message": "File uploaded successfully",
        "rows": len(df)
    }