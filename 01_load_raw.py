# Run in Google Colab. Loads the Sparkov simulated card data into BigQuery.
from google.colab import auth
auth.authenticate_user()

import kagglehub
import pandas as pd
from google.cloud import bigquery

PROJECT_ID = "card-fraud-quality"
client = bigquery.Client(project=PROJECT_ID)
client.create_dataset("raw", exists_ok=True)

path = kagglehub.dataset_download("kartik2112/fraud-detection")
table_id = f"{PROJECT_ID}.raw.transactions"

for i, name in enumerate(["fraudTrain.csv", "fraudTest.csv"]):
    df = pd.read_csv(f"{path}/{name}", dtype=str)
    df = df.drop(columns=["Unnamed: 0"])
    df["source_file"] = name
    config = bigquery.LoadJobConfig(
        write_disposition="WRITE_TRUNCATE" if i == 0 else "WRITE_APPEND"
    )
    client.load_table_from_dataframe(df, table_id, job_config=config).result()
    print(name, len(df), "rows loaded")
