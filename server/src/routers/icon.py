from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session

from auth import get_current_admin
from configs import APPS_DIR
from database import get_db
from helpers import download, get_app
from models import Admin

router = APIRouter(prefix="/apps/{app_id}/icon", tags=["App Icon"])


@router.api_route("/", methods=["GET", "HEAD"])
def download_icon(
  app_id: int,
  db: Session = Depends(get_db),
):
  get_app(app_id, db)
  path = APPS_DIR / str(app_id) / "icon.png"
  if not path.is_file():
    raise HTTPException(404, "Icon not found")
  return FileResponse(path, media_type="image/png")


@router.put("/", status_code=204)
def upload_icon(
  app_id: int,
  file: UploadFile = File(...),
  db: Session = Depends(get_db),
  admin: Admin = Depends(get_current_admin),
):
  get_app(app_id, db)

  if file.content_type != "image/png":
    raise HTTPException(status_code=400, detail="Invalid file type")

  path = APPS_DIR / str(app_id) / "icon.png"
  path.parent.mkdir(parents=True, exist_ok=True)

  download(path, file)


@router.delete("/", status_code=204)
def delete_icon(
  app_id: int, db: Session = Depends(get_db), admin: Admin = Depends(get_current_admin)
):
  get_app(app_id, db)
  path = APPS_DIR / str(app_id) / "icon.png"

  path.unlink(missing_ok=True)
