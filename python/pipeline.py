"""
Run SQL steps from sql/pipeline_manifest.json against BigQuery, then optional validations.

Usage (from repository root):
  export GCP_PROJECT=your-project-id
  pip install -r python/requirements.txt
  python python/pipeline.py
"""

from __future__ import annotations

import json
import logging
import os
import sys
from pathlib import Path

_SCRIPT_DIR = Path(__file__).resolve().parent
if str(_SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(_SCRIPT_DIR))

from bq_executor import BigQueryScriptExecutor, build_default_client, read_sql_file
from validations import all_ok
from validations_bq import run_all_validations

logger = logging.getLogger(__name__)


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent


def _progress_bar(current: int, total: int, width: int = 24) -> str:
    if total <= 0:
        return "[?]"
    ratio = max(0.0, min(1.0, current / total))
    filled = int(round(ratio * width))
    return f"[{'#' * filled}{'-' * (width - filled)}] {current}/{total} ({int(ratio * 100)}%)"

def _split_sql_statements(sql_text: str) -> list[str]:
    # Simple splitter for our repo scripts (no semicolons inside strings).
    statements: list[str] = []
    buff: list[str] = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if stripped.startswith("--") or stripped == "":
            continue
        buff.append(line)
        if stripped.endswith(";"):
            statements.append("\n".join(buff).strip())
            buff = []
    if buff:
        statements.append("\n".join(buff).strip())
    return statements


def load_manifest() -> list[dict]:
    manifest_path = repo_root() / "sql" / "pipeline_manifest.json"
    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    return list(data["steps"])


def resolve_project() -> str:
    return (
        os.environ.get("GCP_PROJECT")
        or os.environ.get("GOOGLE_CLOUD_PROJECT")
        or ""
    ).strip()


def _load_dotenv_if_present() -> None:
    try:
        from dotenv import load_dotenv
    except ImportError:
        return
    env_path = repo_root() / ".env"
    if env_path.is_file():
        load_dotenv(env_path)

def _configure_logging() -> None:
    logging.basicConfig(
        level=os.environ.get("LOG_LEVEL", "INFO").upper(),
        format="%(asctime)s %(levelname)s %(name)s - %(message)s",
    )


def main() -> int:
    _configure_logging()
    _load_dotenv_if_present()
    root = repo_root()
    project = resolve_project()
    try:
        client = build_default_client(project)
    except RuntimeError as e:
        logger.error(str(e))
        return 1

    executor = BigQueryScriptExecutor(client)
    steps = load_manifest()
    total_steps = len(steps)
    for idx, step in enumerate(steps, start=1):
        rel = step["path"]
        path = root / rel
        step_id = step.get("id", rel)
        logger.info("%s Running %s …", _progress_bar(idx, total_steps), step_id)

        if "descriptions" in str(step_id):
            logger.info("Documentation step started (%s).", step_id)
            sql_text = read_sql_file(path)
            statements = _split_sql_statements(sql_text)
            total_stmt = len(statements)
            for sidx, stmt in enumerate(statements, start=1):
                logger.info(
                    "  %s %s (statement %s/%s)",
                    _progress_bar(sidx, total_stmt, width=16),
                    step_id,
                    sidx,
                    total_stmt,
                )
                executor.run_script(stmt)
            logger.info("Documentation step finished (%s).", step_id)
            continue

        executor.run_script(read_sql_file(path))

    logger.info("Running validations …")
    findings = run_all_validations(client)
    for f in findings:
        if f.ok:
            logger.info("[OK] %s: %s", f.code, f.message)
            continue
        logger.error("[FAIL] %s: %s", f.code, f.message)

    return 0 if all_ok(findings) else 2


if __name__ == "__main__":
    raise SystemExit(main())
