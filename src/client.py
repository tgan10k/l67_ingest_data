import time
import logging
import pandas as pd
from uuid import uuid4
from pathlib import Path
from dataclasses import dataclass
from requests.exceptions import RequestException
from concurrent.futures import TimeoutError as FutureTimeoutError

import psycopg
from psycopg import sql
from psycopg.rows import dict_row

from google.cloud import bigquery
from google.oauth2 import service_account
from google.auth.exceptions import TransportError
from google.api_core.exceptions import (
    BadRequest, Forbidden, NotFound, GoogleAPICallError, RetryError
)

logger = logging.getLogger(__name__)

_POSTGRES_RETRYABLE_STATES = {
    "08001", "08003", "08006",
    "57P01", "57P02", "57P03",
    "53300"
}

_RETRYABLE_REASONS = {
    "backendError",
    "internalError",
    "jobBackendError",
    "jobInternalError",
    "jobRateLimitExceeded",
    "rateLimitExceeded"
}

_RPC_ERRORS = (
    GoogleAPICallError,
    RetryError,
    TransportError,
    RequestException,
    FutureTimeoutError
)


@dataclass
class PostgresConfig:
    run_id: str
    host: str
    port: str = 5432
    database: str = "postgres"
    user: str = "postgres"
    password: str = "postgres"

class PostgresClient:
    def __init__(self, cfg: PostgresConfig):
        self.conninfo = (
            f"host={cfg.host} port={cfg.port} dbname={cfg.database} "
            f"user={cfg.user} password={cfg.password} connect_timeout=15"
        )
        self.conn = None

    def _connect(self):
        if not self.conn or self.conn.closed:
            self.conn = psycopg.connect(
                self.conninfo,
                autocommit = True,
                row_factory = dict_row
            )
        return self.conn

    def _query(self, query: str, *, params: dict | None = None, max_attempts: int = 2):
        for attempt in range(1, max_attempts + 1):
            try:
                conn = self._connect()

                with conn.cursor() as cur:
                    cur.execute(query, params)

                    if cur.description is None:
                        return []
                    return cur.fetchall()

            except psycopg.Error as error:
                retryable = (
                    error.sqlstate in _POSTGRES_RETRYABLE_STATES
                    or (
                        error.sqlstate is None
                        and isinstance(error, psycopg.OperationalError)
                    )
                )

                if not retryable or attempt == max_attempts:
                    logger.exception(f"Query failed: query={query} - error={error}")
                    raise error

                delay = 2 * min(attempt - 1, 5)
                logger.warning(f"Retrying query: retry={attempt}/{max_attempts} in {delay} - error={error}")
                time.sleep(delay)
                continue


    def query_from_file(
        self, 
        sql_path: Path, 
        *, 
        params: dict | None = None, 
        identifiers: dict[str, sql.Identifier] | None = None
    ):
        query = sql.SQL(
            sql_path.read_text(encoding="utf-8")
        )
        if identifiers:
            query = query.format(**identifiers)
        return self._query(query, params=params)
        
    def close(self):
        if self.conn:
            self.conn.close()
            self.conn = None

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        self.close()


class QueryOutcomeUnknown(RuntimeError):
    """The query may have run. Use the job reference to check its outcome."""

    def __init__(self, job_id: str) -> None:
        self.job_id = job_id
        super().__init__(f"Query outcome unknown for job_id={job_id}")

@dataclass
class BigqueryConfig:
    run_id: str
    location: str = "asia-southeast1"
    creds: service_account.Credentials | None = None
    sql_path: Path | None = None

class BigqueryClient:
    """Run SQL queries and load local CSV files into BigQuery."""

    def __init__(self, cfg: BigqueryConfig):
        """Initialize the client with the supplied BigQuery configuration.

        Args:
            cfg: Configuration used to initialize the client.
        """
        self._run_id = cfg.run_id

        _creds = _project_id = None
        if cfg.creds:
            _creds = cfg.creds
            _project_id = _creds.project_id

        self._client = bigquery.Client(
            credentials = _creds, 
            project = _project_id,
            location = cfg.location
        )

    def _get_query_job(self, job_id: str) -> bigquery.QueryJob:
        try:
            return self._client.get_job(job_id)
        except _RPC_ERRORS as exc:
            logger.exception(f"Could not verify query: job_id={job_id}")
            raise QueryOutcomeUnknown(job_id) from exc
    
    def query(
        self, 
        query: str,
        name: str,
        *,
        parameters: dict = None,
        max_attempts: int = 3
    ) -> bigquery.table.RowIterator:

        if max_attempts < 1:
            raise ValueError("max_attempts must be positive")

        query_parameters = [bigquery.ScalarQueryParameter("run_id", "STRING", self._run_id)]
        if parameters:
            for col_name, param in parameters.items():
                query_parameters.append(bigquery.ScalarQueryParameter(col_name, param["type"], param["value"]))

        job_config = bigquery.QueryJobConfig(query_parameters=query_parameters)

        query_id = uuid4().hex
        for attempt in range(1, max_attempts + 1):
            job_id = f"{name}_{attempt}_{query_id}"
            started_at = time.monotonic()
            try:
                job = self._client.query(
                    query,
                    job_id = job_id,
                    job_config = job_config,
                    job_retry = None
                )
            except (BadRequest, Forbidden, NotFound):
                logger.exception(f"Query submission rejected: name={name} job_id={job_id}")
                raise
            except _RPC_ERRORS:
                logger.warning(f"Checking query submission: name={name} job_id={job_id}")
                job = self._get_query_job(job_id)

            try:
                rows = job.result()
            except _RPC_ERRORS as first_error:
                error = first_error
                if job.state != "DONE" or not job.error_result:
                    logger.warning(f"Checking query result: name-={name} job_id={job_id}")
                    job = self._get_query_job(job_id)
                    try:
                        rows = job.result(job_retry=None)
                    except _RPC_ERRORS as second_error:
                        if job.state != "DONE" or not job.error_result:
                            logger.exception(f"Query outcome unknown: name={name} job_id={job_id}")
                            raise QueryOutcomeUnknown(job_id) from second_error
                        error = second_error
            else:
                error = None

            if error is not None:
                reason = job.error_result.get("reason")
                if reason not in _RETRYABLE_REASONS or attempt == max_attempts:
                    logger.exception(f"Query failed: name={name} job_id={job_id} reason={reason}")
                    raise error
                
                delay = 2 * min(attempt - 1, 5)
                logger.info(f"Retrying query: name={name} job_id={job_id} reason={reason} in {delay}")
                time.sleep(delay)
                continue

            
            logger.info(f"Query completed name={name} job_id={job_id} elapsed_s={(time.monotonic() - started_at):.2f}")
            return rows

        raise AssertionError("No query attempt result")

    def query_from_file(
        self, 
        sql_path: Path, 
        *,
        parameters: dict = None,
        max_attempts: int = 3
    ) -> bigquery.table.RowIterator:
        """Execute a SQL query file.

        Args:
            sql_path: Path to the file containing the SQL query.
            parameters: Optional mapping from named SQL parameters to
                their values. Omit the `@` prefix from the keys. 
                For example, use `{"run_id": "abc123"}` for `@run_id`.

        Returns:
            An iterator over the rows returned by BigQuery.
        """
        query = sql_path.read_text("utf-8")
        return self.query(query, sql_path.stem, parameters = parameters, max_attempts = max_attempts)


    def load_from_df(
        self,
        table: str,
        df: pd.DataFrame,
        schema: list,
    ) -> None:
        """Load a dataframe into a BigQuery table.

        Args:
            table: Destination table ID in `dataset.table` format.
            file_path: Path to the CSV file.
            schema: Mapping from column names to BigQuery data types,
        """

        job_config = bigquery.LoadJobConfig(
            schema = [
                bigquery.SchemaField(col, val)
                for col, val in schema.items()
            ],
            create_disposition = bigquery.CreateDisposition.CREATE_IF_NEEDED,
            write_disposition = bigquery.WriteDisposition.WRITE_APPEND
        )
               
        job = self._client.load_table_from_dataframe(
            df,
            table,
            job_config=job_config
        )
        logger.info(f"{self._run_id} -> {table}: {len(df)} rows")
