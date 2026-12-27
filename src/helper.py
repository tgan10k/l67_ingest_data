import json
import logging
import pandas as pd
from psycopg import sql
from pathlib import Path
from datetime import datetime

from src.client import BigqueryClient, PostgresClient


logger = logging.getLogger(__name__)

def setup_logging(level: int = logging.INFO) -> None:
    formatter = logging.Formatter(
        fmt=(
            "%(asctime)s | %(levelname)-8s | "
            "%(name)-15s | %(message)s"
        ),
        datefmt="%Y-%m-%d %H:%M:%S",
    )

    console_handler = logging.StreamHandler()
    console_handler.setFormatter(formatter)
    
    logging.basicConfig(
        level = level,
        handlers = [console_handler],
        force = True
    )

def setup_bq(bq_client: BigqueryClient, sql_dir: Path):
    bq_client.query_from_file(sql_dir/"0_create_datasets_tables.sql")
    logger.info("Success: Setup BigQuery")

def get_source_schema():
    with open("./src/source_schema.json", "r", encoding="utf-8") as file:
        source_schema = json.load(file)
    logger.info("Success: Get Source Schema")
    return source_schema

def get_watermark(bq_client: BigqueryClient, sql_dir: Path):
    watermarks = {
        row.source_table: row.last_watermark_value
        for row in bq_client.query_from_file(sql_dir/"1_1_get_watermark.sql")
    }
    logger.info("Success: Get Watermarks")
    return watermarks

def fetch_raw_data(pg_client: PostgresClient, sql_dir: Path, table: str, last_watermark: datetime, current_watermark: datetime):
    with pg_client:
        data = pg_client.query_from_file(
            sql_dir/"1_2_fetch_source_data.sql",
            identifiers={"raw_table": sql.Identifier("public", table)},
            params={
                "last_watermark": last_watermark, 
                "current_watermark": current_watermark
            }
        )
    logger.info(f"Success: Fetch raw data from {table} PostgreSQL")
    return data

def load_raw_data(bq_client: BigqueryClient, table: str, cols: dict, df: pd.DataFrame):
    bq_client.load_from_df("banking_raw."+table, df, cols)
    logger.info("Success: Load raw data to BigQuery")

def load_to_bronze(bq_client: BigqueryClient, sql_dir: Path):
    bq_client.query_from_file(sql_dir/"2_load_to_bronze.sql")
    logger.info("Success: Load data to Bronze Layer")

def set_watermark(bq_client: BigqueryClient, sql_dir: Path, table: str, last_watermark_time: datetime):
    bq_client.query_from_file(
        sql_dir/"1_3_set_watermark.sql", 
        parameters = {
            "source_table": {"type": "STRING", "value": table},
            "last_watermark_time": {"type": "TIMESTAMP", "value": last_watermark_time}
        }
    )
    logger.info("Success: Update Watermarks")