import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
SERVER_DIR = BASE_DIR.parent
REPO_ROOT = SERVER_DIR.parent
STATIC_DIR = BASE_DIR / "static"
APPS_DIR = BASE_DIR / "apps"
WEB_DIST_DIR = Path(os.environ.get("WEB_DIST_DIR", REPO_ROOT / "web" / "dist")).resolve()

_raw_cors_origins = os.environ.get("CORS_ORIGINS", "*").strip()
CORS_ORIGINS: list[str] = (
  ["*"]
  if not _raw_cors_origins or _raw_cors_origins == "*"
  else [origin.strip().rstrip("/") for origin in _raw_cors_origins.split(",") if origin.strip()]
)
