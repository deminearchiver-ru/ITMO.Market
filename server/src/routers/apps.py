import re
import shutil
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, literal_column, select, text
from sqlalchemy.orm import Session, selectinload

from ..auth import get_current_admin
from ..configs import APPS_DIR
from ..database import apps_fts, get_db
from ..helpers import get_app
from ..models import App, Category
from ..schemas import AppCreate, AppList, AppSchema, AppUpdate

router = APIRouter(
  prefix="/apps",
  tags=["App Data"],
)


@router.get("/", response_model=AppList)
def get_apps(
  db: Session = Depends(get_db),
  limit: int = Query(20, ge=1, le=100),
  offset: int = Query(0, ge=0),
  category: str | None = None,
  search: str | None = None,
) -> AppList:

  query = select(App.id)

  if category:
    query = query.join(App.category).where(Category.slug == category)

  tokens = re.findall(r"\w+", search or "", flags=re.UNICODE)

  if tokens:
    fts_query = " AND ".join(f'"{token}"' for token in tokens)
    query = (
      query.join(apps_fts, literal_column("apps.rowid") == apps_fts.c.rowid)
      .where(text("apps_fts MATCH :fts_query"))
      .params(fts_query=fts_query)
    )
    query = query.add_columns(apps_fts.c.rank.label("rank"))
  filtered = query.subquery()

  total = db.scalar(select(func.count()).select_from(filtered)) or 0

  order_by = (filtered.c.rank, App.id.desc()) if tokens else (App.created_at.desc(), App.id.desc())
  items = db.scalars(
    select(App)
    .join(filtered, App.id == filtered.c.id)
    .options(selectinload(App.category))
    .order_by(*order_by)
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
