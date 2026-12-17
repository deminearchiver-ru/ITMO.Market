from pathlib import Path
from uuid import UUID

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from fastapi import Path as ApiPath
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session

from ..auth import get_current_admin
from ..configs import APPS_DIR
from ..database import get_db
from ..helpers import download, get_app

router = APIRouter(prefix="/apps/{app_id}/screenshots", tags=["App Screenshots"])


def get_screenshots(app_id: UUID) -> int:
  directory = APPS_DIR / str(app_id) / "screenshots"
  if not directory.is_dir():
    return 0
  return len(list(directory.glob("*.png")))
  # return sorted(
  #  (
  #    path for path in directory.glob('*.png')
  #    if path.stem.isdigit()
  #  ),
  #  key=lambda path: int(path.stem)
  # )


@router.get("/{screenshot_id}")
@router.head("/{screenshot_id}", include_in_schema=False)
def download_screenshot(
  app_id: UUID, screenshot_id: int = ApiPath(ge=0), db: Session = Depends(get_db)
) -> FileResponse:
  get_app(app_id, db)

  screenshots = get_screenshots(app_id)

  if not 0 <= screenshot_id < screenshots:
    raise HTTPException(status_code=404, detail="Screenshot not found")

  return FileResponse(
    APPS_DIR / str(app_id) / "screenshots" / f"{screenshot_id}.png", media_type="image/png"
  )


@router.get("/")
def get_screenshots_for_app(app_id: UUID, db: Session = Depends(get_db)) -> list[str]:
  get_app(app_id, db)
  path = f"api/v1/apps/{app_id}/screenshots"
  return [path + f"/{i}" for i in range(get_screenshots(app_id))]


def get_screenshot_path(app_id: UUID, screenshot_id: int) -> Path:
  return APPS_DIR / str(app_id) / f"screenshots/{screenshot_id}.png"


@router.post("/", status_code=201, dependencies=[Depends(get_current_admin)])
def upload_screenshot(
  app_id: UUID,
  file: UploadFile = File(...),
  db: Session = Depends(get_db),
) -> int:
  get_app(app_id, db)

  if file.content_type != "image/png":
    raise HTTPException(status_code=400, detail="Invalid file type")

  screenshot_id = get_screenshots(app_id)

  path = get_screenshot_path(app_id, screenshot_id)
  path.parent.mkdir(parents=True, exist_ok=True)

  download(path, file)

  return screenshot_id


@router.delete("/{screenshot_id}", status_code=204, dependencies=[Depends(get_current_admin)])
def delete_screenshot(
  app_id: UUID,
  screenshot_id: int = ApiPath(ge=0),
  db: Session = Depends(get_db),
) -> None:
  get_app(app_id, db)

  screenshots = get_screenshots(app_id)

  if not 0 <= screenshot_id < screenshots:
    raise HTTPException(status_code=404, detail="Screenshot not found")

  get_screenshot_path(app_id, screenshot_id).unlink()
  for i in range(screenshot_id + 1, screenshots):
    get_screenshot_path(app_id, i).rename(get_screenshot_path(app_id, i - 1))
