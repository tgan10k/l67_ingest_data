import os
import logging
import pandas as pd
from uuid import uuid4
from pathlib import Path
from dotenv import load_dotenv
from datetime import datetime, timezone
from google.oauth2 import service_account

from src.client import (
    PostgresConfig, PostgresClient, BigqueryConfig, BigqueryClient
)
from src.helper import (
    setup_logging,
    setup_bq, 
    get_source_schema, 
    get_watermark, 
    fetch_raw_data, 
    load_raw_data, 
    load_to_bronze, 
    set_watermark
)

logger = logging.getLogger(__name__)
load_dotenv()
setup_logging()

class ETL:
    def __init__(self):
        run_time = datetime.now(timezone.utc).strftime("%Y-%m-%d_%H-%M-%S")
        self.run_id = f"run_{run_time}_{str(uuid4())[:6]}"

        # PostgreSQL
        pg_cfg = PostgresConfig(
            run_id=self.run_id,
            host=os.getenv("POSTGRES_HOST"),
            port=os.getenv("POSTGRES_PORT"),
            database=os.getenv("POSTGRES_DB"),
            user=os.getenv("POSTGRES_USER"),
            password=os.getenv("POSTGRES_PASSWORD")
        )
        self.pg_client = PostgresClient(pg_cfg)

        # BigQuery
        bq_cfg = BigqueryConfig(
            run_id=self.run_id,
            creds=service_account.Credentials.from_service_account_file(os.getenv("BIGQUERY_CRED_FILE"))
        )
        self.bq_client = BigqueryClient(bq_cfg)

        #
        self.sql_dir = Path(os.getenv("SQL_PATH"))

    def process_bronze(self):
        setup_bq(self.bq_client, self.sql_dir)

        schema = get_source_schema()

        current_watermark = datetime.now(timezone.utc)
        watermarks = get_watermark(self.bq_client, self.sql_dir)
        
        for table, cols in schema.items():
            last_watermark = watermarks.get(table) if watermarks else None

            data = fetch_raw_data(self.pg_client, self.sql_dir, table, last_watermark, current_watermark)

            df = pd.DataFrame(data)
            df["run_id"] = self.run_id

            load_raw_data(self.bq_client, table, cols, df)
            set_watermark(self.bq_client, self.sql_dir, table, current_watermark)

        load_to_bronze(self.bq_client, self.sql_dir)

    def run(self):
        self.process_bronze()

if __name__ == "__main__":
    etl = ETL()
    etl.run()