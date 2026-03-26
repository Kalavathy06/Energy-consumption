from fastapi import APIRouter, UploadFile, File
import pandas as pd
from io import StringIO

router = APIRouter()

@router.post("/csv")
async def upload_csv(file: UploadFile = File(...)):
    content = await file.read()
    df = pd.read_csv(StringIO(content.decode()))
    # TODO: Store df in database
    return {"rows": len(df), "columns": list(df.columns)}