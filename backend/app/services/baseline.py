import pandas as pd

def calculate_baseline(df):
    df = df.sort_values("timestamp")

    df["baseline"] = df["kwh"].rolling(window=28).mean()

    return df