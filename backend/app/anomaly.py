import pandas as pd

def detect_anomalies(df: pd.DataFrame, threshold: float = 0.2):
    df['anomaly'] = df['consumption'] > df['baseline'] * (1 + threshold)
    return df[df['anomaly']]