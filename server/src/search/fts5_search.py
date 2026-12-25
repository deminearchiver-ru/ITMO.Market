import re

from sqlalchemy import Engine, Float, Integer, column, func, literal_column, select, table, text
from sqlalchemy.orm import Session, selectinload

from ..models import App, Category
from ..schemas import AppList, AppSchema

apps_fts = table("apps_fts", column("rowid", Integer), column("rank", Float))

_CYRILLIC_WORD_RE = re.compile(r"^[а-я]+$")

# Ordered longest-first so multi-character Russian inflection endings are stripped cleanly.
_RU_ENDINGS: tuple[str, ...] = (
  "иями",
  "ями",
  "ами",
  "ого",
  "его",
  "ому",
  "ему",
  "ыми",
  "ими",
  "ать",
  "ять",
  "ить",
  "еть",
  "ой",
  "ей",
  "ий",
  "ый",
  "ая",
  "яя",
  "ое",
  "ее",
  "ие",
  "ые",
  "ов",
  "ев",
  "ом",
  "ем",
  "ам",
  "ям",
  "ах",
  "ях",
  "ия",
  "ии",
  "ию",
  "ью",
  "а",
  "я",
  "у",
  "ю",
  "е",
  "и",
  "ы",
  "о",
  "ь",
)

_NORM_EXPR = "replace(replace({col}, 'ё', 'е'), 'Ё', 'Е')"


def _normalize_text(value: str) -> str:
  return value.lower().replace("ё", "е")


def _stem_ru(token: str) -> str:
  if len(token) < 4 or not _CYRILLIC_WORD_RE.match(token):
    return token
  for ending in _RU_ENDINGS:
    if token.endswith(ending) and len(token) - len(ending) >= 3:
      return token[: -len(ending)]
  return token


def _build_fts_query(search: str) -> str:
  tokens = re.findall(r"\w+", _normalize_text(search), flags=re.UNICODE)
  if not tokens:
    return ""

  clauses: list[str] = []
  for token in tokens:
    stem = _stem_ru(token)
    if stem != token:
      clauses.append(f'("{token}"* OR "{stem}"*)')
    else:
      clauses.append(f'"{token}"*')
  return " AND ".join(clauses)


def _fts_insert_values(prefix: str) -> str:
  cat_subquery = f"COALESCE((SELECT name FROM categories WHERE id = {prefix}.category_id), '')"
  return ", ".join(
    [
      f"{prefix}.rowid",
      _NORM_EXPR.format(col=f"{prefix}.name"),
      _NORM_EXPR.format(col=f"{prefix}.package_name"),
      _NORM_EXPR.format(col=f"{prefix}.description_short"),
      _NORM_EXPR.format(col=f"{prefix}.developer"),
      _NORM_EXPR.format(col=cat_subquery),
      _NORM_EXPR.format(col=f"{prefix}.description_full"),
    ]
  )


def init_fts(bind_engine: Engine) -> None:
  with bind_engine.begin() as conn:
    existing_sql = conn.execute(
      text("SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'apps_fts'")
    ).scalar()

    needs_rebuild = existing_sql is None or (
      "category_name" not in existing_sql or "content='apps'" in existing_sql
    )

    if needs_rebuild:
      conn.execute(text("DROP TRIGGER IF EXISTS apps_ai"))
      conn.execute(text("DROP TRIGGER IF EXISTS apps_ad"))
      conn.execute(text("DROP TRIGGER IF EXISTS apps_au"))
      conn.execute(text("DROP TRIGGER IF EXISTS categories_au"))
      conn.execute(text("DROP TABLE IF EXISTS apps_fts"))

    conn.execute(
      text("""
      CREATE VIRTUAL TABLE IF NOT EXISTS apps_fts
      USING fts5(
        name,
        package_name,
        description_short,
        developer,
        category_name,
        description_full,
        tokenize='unicode61'
      )
    """)
    )

    conn.execute(
      text(f"""
      CREATE TRIGGER IF NOT EXISTS apps_ai AFTER INSERT ON apps BEGIN
        INSERT INTO apps_fts(
          rowid, name, package_name, description_short, developer, category_name, description_full
        )
        VALUES ({_fts_insert_values("new")});
      END
    """)
    )

    conn.execute(
      text("""
      CREATE TRIGGER IF NOT EXISTS apps_ad AFTER DELETE ON apps BEGIN
        DELETE FROM apps_fts WHERE rowid = old.rowid;
      END
    """)
    )

    conn.execute(
      text(f"""
      CREATE TRIGGER IF NOT EXISTS apps_au AFTER UPDATE ON apps BEGIN
        DELETE FROM apps_fts WHERE rowid = old.rowid;
        INSERT INTO apps_fts(
          rowid, name, package_name, description_short, developer, category_name, description_full
        )
        VALUES ({_fts_insert_values("new")});
      END
    """)
    )

    conn.execute(
      text(f"""
      CREATE TRIGGER IF NOT EXISTS categories_au AFTER UPDATE OF name ON categories BEGIN
        DELETE FROM apps_fts WHERE rowid IN (SELECT rowid FROM apps WHERE category_id = new.id);
        INSERT INTO apps_fts(
          rowid, name, package_name, description_short, developer, category_name, description_full
        )
        SELECT
          apps.rowid,
          {_NORM_EXPR.format(col="apps.name")},
          {_NORM_EXPR.format(col="apps.package_name")},
          {_NORM_EXPR.format(col="apps.description_short")},
          {_NORM_EXPR.format(col="apps.developer")},
          {_NORM_EXPR.format(col="new.name")},
          {_NORM_EXPR.format(col="apps.description_full")}
        FROM apps
        WHERE apps.category_id = new.id;
      END
    """)
    )

    if needs_rebuild:
      conn.execute(
        text(f"""
        INSERT INTO apps_fts(
          rowid, name, package_name, description_short, developer, category_name, description_full
        )
        SELECT
          apps.rowid,
          {_NORM_EXPR.format(col="apps.name")},
          {_NORM_EXPR.format(col="apps.package_name")},
          {_NORM_EXPR.format(col="apps.description_short")},
          {_NORM_EXPR.format(col="apps.developer")},
          {_NORM_EXPR.format(col="COALESCE(categories.name, '')")},
          {_NORM_EXPR.format(col="apps.description_full")}
        FROM apps
        LEFT JOIN categories ON categories.id = apps.category_id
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

  fts_query = _build_fts_query(search)

  if fts_query:
    rank = literal_column("bm25(apps_fts, 10.0, 6.0, 5.0, 4.0, 3.0, 1.0)").label("rank")
    query = (
      query.join(apps_fts, literal_column("apps.rowid") == apps_fts.c.rowid)
      .where(text("apps_fts MATCH :fts_query"))
      .params(fts_query=fts_query)
      .add_columns(rank)
    )

  filtered = query.subquery()

  total = db.scalar(select(func.count()).select_from(filtered)) or 0

  order_by = (
    (filtered.c.rank, App.id.desc()) if fts_query else (App.created_at.desc(), App.id.desc())
  )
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
