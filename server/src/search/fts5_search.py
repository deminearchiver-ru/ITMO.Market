import re

from sqlalchemy import Engine, Float, Integer, column, func, literal_column, select, table, text
from sqlalchemy.orm import Session, selectinload

from ..models import App, Category
from ..schemas import AppList, AppSchema

apps_fts = table("apps_fts", column("rowid", Integer), column("rank", Float))


def init_fts(bind_engine: Engine) -> None:
  with bind_engine.begin() as conn:
    conn.execute(
      text("""
      CREATE VIRTUAL TABLE IF NOT EXISTS apps_fts
      USING fts5(
        name,
        description_short,
        description_full,
        content='apps',
        content_rowid='rowid',
        tokenize='unicode61'
      )
    """)
    )

    conn.execute(
      text("""
      CREATE TRIGGER IF NOT EXISTS apps_ai AFTER INSERT ON apps BEGIN
        INSERT INTO apps_fts(rowid,name,description_short,description_full)
        VALUES (new.rowid,new.name,new.description_short,new.description_full);
      END
    """)
    )

    conn.execute(
      text("""
      CREATE TRIGGER IF NOT EXISTS apps_ad AFTER DELETE ON apps BEGIN
        INSERT INTO apps_fts(apps_fts,rowid,name,description_short,description_full)
        VALUES ('delete',old.rowid,old.name,old.description_short,old.description_full);
      END
    """)
    )

    conn.execute(
      text("""
      CREATE TRIGGER IF NOT EXISTS apps_au AFTER UPDATE ON apps BEGIN
        INSERT INTO apps_fts(apps_fts,rowid,name,description_short,description_full)
        VALUES ('delete',old.rowid,old.name,old.description_short,old.description_full);

        INSERT INTO apps_fts(rowid,name,description_short,description_full)
        VALUES (new.rowid,new.name,new.description_short,new.description_full);
      END
    """)
    )


def search_apps(
  db: Session,
  search: str,
  category: str | None,
  limit: int,
  offset: int,
) -> AppList:
  query = select(App.id)

  if category:
    query = query.join(App.category).where(Category.slug == category)

  tokens = re.findall(r"\w+", search, flags=re.UNICODE)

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
