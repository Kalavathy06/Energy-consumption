def detect_anomalies(df, threshold=0.2):
    df["deviation"] = (df["kwh"] - df["baseline"]) / df["baseline"]

    df["is_anomaly"] = df["deviation"] > threshold

    anomalies = df[df["is_anomaly"] == True]

    return anomalies