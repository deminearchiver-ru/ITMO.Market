from pathlib import Path
from uuid import UUID

from fastapi import Depends, HTTPException, UploadFile
from sqlalchemy.orm import Session

from .database import get_db
from .models import App


def download(path: Path, file: UploadFile) -> None:
  with path.open("wb") as f:
    while chunk := file.file.read(1024 * 1024):
      f.write(chunk)


def get_app(app_id: UUID, db: Session = Depends(get_db)) -> App:
  app = db.get(App, app_id)
  if not app:
    raise HTTPException(404, "App not found")
  return app
