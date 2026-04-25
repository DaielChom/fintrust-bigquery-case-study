"""BigQuery script execution behind a small protocol (testability)."""

from __future__ import annotations

import logging
import time
from pathlib import Path
from typing import Protocol, runtime_checkable

from google.api_core.exceptions import BadRequest
from google.cloud import bigquery

logger = logging.getLogger(__name__)


@runtime_checkable
class SqlScriptExecutor(Protocol):
    def run_script(self, sql_text: str) -> None:
        """Execute a possibly multi-statement SQL script and wait for completion."""


class BigQueryScriptExecutor:
    def __init__(self, client: bigquery.Client) -> None:
        self._client = client

    def run_script(self, sql_text: str) -> None:
        max_attempts = 8
        for attempt in range(1, max_attempts + 1):
            try:
                job = self._client.query(sql_text)
                job.result()
                return
            except BadRequest as e:
                msg = str(e)
                is_table_update_rate_limit = (
                    "Exceeded rate limits: too many table update operations" in msg
                )
                if not is_table_update_rate_limit or attempt == max_attempts:
                    raise

                # BigQuery enforces per-table metadata update rate limits. Column descriptions
                # trigger multiple ALTER operations; we back off and retry the whole script.
                sleep_s = min(2**attempt, 60)
                logger.warning(
                    "BigQuery metadata update rate limit hit. Retrying in %ss (attempt %s/%s).",
                    sleep_s,
                    attempt,
                    max_attempts,
                )
                time.sleep(sleep_s)


def read_sql_file(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def build_default_client(project: str | None) -> bigquery.Client:
    if not project or not str(project).strip():
        raise RuntimeError(
            "GCP_PROJECT (or GOOGLE_CLOUD_PROJECT) must be set to run the pipeline against BigQuery."
        )
    return bigquery.Client(project=project)


class RecordingExecutor:
    """Captures SQL for tests."""

    def __init__(self) -> None:
        self.scripts: list[str] = []

    def run_script(self, sql_text: str) -> None:
        self.scripts.append(sql_text)
