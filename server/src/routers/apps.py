import logging
import shutil
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

from ..auth import get_current_admin
from ..configs import APPS_DIR
from ..database import get_db
from ..helpers import get_app
from ..models import App, AppEmbedding, Category
from ..schemas import AppCreate, AppList, AppSchema, AppUpdate
from ..search import fts5_search, vector_search

logger = logging.getLogger(__name__)

router = APIRouter(
  prefix="/apps",
  tags=["App Data"],
)


def _try_sync_embedding(db: Session, app: App) -> None:
  try:
    vector_search.sync_embedding(db, app)
  except Exception:
    logger.exception("Failed to sync vector embedding for app %s", app.id)


def _has_embeddings(db: Session, category: str | None) -> bool:
  query = (
    select(AppEmbedding.app_id)
    .join(App, App.id == AppEmbedding.app_id)
    .where(AppEmbedding.model_id == vector_search.MODEL_ID)
  )
  if category:
    query = query.join(App.category).where(Category.slug == category)
  return db.scalar(query.limit(1)) is not None


@router.get("/", response_model=AppList)
def get_apps(
  db: Session = Depends(get_db),
  limit: int = Query(20, ge=1, le=100),
  offset: int = Query(0, ge=0),
  category: str | None = None,
  search: str | None = None,
  vector: bool = True,
) -> AppList:
  if search and search.strip():
    if vector and _has_embeddings(db, category):
      try:
        return vector_search.search_apps(db, search, category, limit, offset)
      except Exception:
        logger.exception("Vector search failed for query %r; falling back to FTS5", search)
    return fts5_search.search_apps(db, search, category, limit, offset)

  query = select(App)

  if category:
    query = query.join(App.category).where(Category.slug == category)

  total = db.scalar(select(func.count()).select_from(query.subquery())) or 0

  items = db.scalars(
    query.options(selectinload(App.category))
    .order_by(App.created_at.desc(), App.id.desc())
    .limit(limit)
    .offset(offset)
  ).all()

  return AppList(
    items=[AppSchema.model_validate(item) for item in items],
    total=total,
    limit=limit,
    offset=offset,
    end=offset + limit >= total,
  )


@router.get("/{app_id}", response_model=AppSchema)
def get_app_by_id(app_id: UUID, db: Session = Depends(get_db)) -> AppSchema:
  item = get_app(app_id, db)
  return AppSchema.model_validate(item)


@router.post(
  "/",
  response_model=AppSchema,
  status_code=201,
  dependencies=[Depends(get_current_admin)],
)
def create_app(data: AppCreate, db: Session = Depends(get_db)) -> AppSchema:
  if not db.get(Category, data.category_id):
    raise HTTPException(404, "Category not found")

  if db.scalar(select(App.id).where(App.package_name == data.package_name)):
    raise HTTPException(409, "Package name already exists")

  app = App(**data.model_dump())

  db.add(app)
  db.flush()
  _try_sync_embedding(db, app)
  db.commit()
  db.refresh(app)

  return AppSchema.model_validate(app)


@router.patch(
  "/{app_id}",
  response_model=AppSchema,
  dependencies=[Depends(get_current_admin)],
)
def update_app(
  app_id: UUID,
  data: AppUpdate,
  db: Session = Depends(get_db),
) -> AppSchema:
  app = get_app(app_id, db)

  for key, value in data.model_dump(exclude_unset=True, exclude_none=True).items():
    setattr(app, key, value)

  _try_sync_embedding(db, app)
  db.commit()
  db.refresh(app)

  return AppSchema.model_validate(app)


@router.delete("/{app_id}", status_code=204, dependencies=[Depends(get_current_admin)])
def delete_app(app_id: UUID, db: Session = Depends(get_db)) -> None:
  app = get_app(app_id, db)

  db.delete(app)
  db.commit()
  app_dir = APPS_DIR / str(app_id)
  shutil.rmtree(app_dir, ignore_errors=True)
