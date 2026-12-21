from pathlib import Path
from uuid import UUID

from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile
from fastapi.responses import FileResponse
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..auth import get_current_admin
from ..configs import APPS_DIR
from ..database import get_db
from ..helpers import download, get_app
from ..models import AppBuild
from ..schemas import AppBuildList, AppBuildSchema

router = APIRouter(prefix="/builds", tags=["Builds"])


def get_build(build_id: UUID, db: Session) -> AppBuild:
  item = db.get(AppBuild, build_id)
  if item is None:
    raise HTTPException(404, "Build not found")
  return item


@router.get("/{build_id}", response_model=AppBuildSchema)
def get_build_by_id(build_id: UUID, db: Session = Depends(get_db)) -> AppBuildSchema:
  return AppBuildSchema.model_validate(get_build(build_id, db))


@router.get("/apps/{app_id}")
def get_builds(
  app_id: UUID,
  architecture: str | None = None,
  only_latest: bool = False,
  limit: int = Query(20, ge=1, le=100),
  offset: int = Query(0, ge=0),
  db: Session = Depends(get_db),
) -> AppBuildList:
  get_app(app_id, db)
  query = select(AppBuild).where(AppBuild.app_id == app_id)

  if architecture:
    query = query.where(AppBuild.architecture == architecture)

  if only_latest:
    latest = (
      select(AppBuild.architecture, func.max(AppBuild.version_code).label("version_code"))
      .where(AppBuild.app_id == app_id)
      .group_by(AppBuild.architecture)
      .subquery()
    )
    query = query.join(
      latest,
      (AppBuild.architecture == latest.c.architecture)
      & (AppBuild.version_code == latest.c.version_code),
    )

  total = db.scalar(select(func.count()).select_from(query.subquery())) or 0
  items = db.scalars(
    query.order_by(AppBuild.version_code.desc(), AppBuild.architecture).limit(limit).offset(offset)
  ).all()

  return AppBuildList(
    items=[AppBuildSchema.model_validate(item) for item in items],
    total=total,
    limit=limit,
    offset=offset,
    end=offset + limit >= total,
  )


def get_build_path(app_id: UUID, filename: str) -> Path:
  return APPS_DIR / str(app_id) / "apks" / filename


@router.post(
  "/apps/{app_id}",
  response_model=AppBuildSchema,
  dependencies=[Depends(get_current_admin)],
)
def upload_build(
  app_id: UUID,
  version_name: str = Form(..., pattern=r"^[\w.-]+$"),
  version_code: int = Form(...),
  architecture: str = Form(..., pattern=r"^[\w.-]+$"),
  file: UploadFile = File(...),
  db: Session = Depends(get_db),
) -> AppBuildSchema:
  get_app(app_id, db)

  filename = f"{version_name}-{architecture}.apk"
  path = get_build_path(app_id, filename)
  path.parent.mkdir(parents=True, exist_ok=True)

  duplicate = db.scalar(
    select(AppBuild.id).where(
      AppBuild.app_id == app_id,
      AppBuild.architecture == architecture,
      AppBuild.version_code == version_code,
    )
  )

  if path.is_file() or duplicate:
    raise HTTPException(409, "Build already exists")

  download(path, file)

  build = AppBuild(
    version_name=version_name,
    version_code=version_code,
    architecture=architecture,
    filename=filename,
    size=path.stat().st_size,
    app_id=app_id,
  )

  db.add(build)
  db.commit()
  db.refresh(build)

  return AppBuildSchema.model_validate(build)


@router.delete("/{build_id}", dependencies=[Depends(get_current_admin)])
def delete_build(build_id: UUID, db: Session = Depends(get_db)) -> None:
  build = get_build(build_id, db)
  path = get_build_path(build.app_id, build.filename)

  path.unlink(missing_ok=True)

  db.delete(build)
  db.commit()


@router.get("/{build_id}/download")
@router.head("/{build_id}/download", include_in_schema=False)
def download_build(build_id: UUID, db: Session = Depends(get_db)) -> FileResponse:
  build = get_build(build_id, db)
  path = get_build_path(build.app_id, build.filename)

  if not path.is_file():
    raise HTTPException(404, "File not found")
  return FileResponse(
    path,
    media_type="application/vnd.android.package-archive",
    filename=build.app.package_name + " " + build.filename,
  )
