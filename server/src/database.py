import sqlite_vec
from sqlalchemy import Engine, create_engine, event
from sqlalchemy.orm import sessionmaker

from .models import Base
from .search.fts5_search import apps_fts
from .search.fts5_search import init_fts as _init_fts

DATABASE_URL = "sqlite:///./store.db"

engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})


@event.listens_for(engine, "connect")
def configure_sqlite(dbapi_connection, _connection_record):
  cursor = dbapi_connection.cursor()
  cursor.execute("PRAGMA foreign_keys=ON")
  cursor.close()
  dbapi_connection.enable_load_extension(True)
  try:
    sqlite_vec.load(dbapi_connection)
  finally:
    dbapi_connection.enable_load_extension(False)


SessionLocal = sessionmaker(bind=engine, autoflush=False, expire_on_commit=False)


def get_db():
  db = SessionLocal()
  try:
    yield db
  finally:
    db.close()


def init_db(bind_engine: Engine | None = None):
  target_engine = bind_engine or engine
  Base.metadata.create_all(bind=target_engine)
  init_fts(target_engine)


def init_fts(bind_engine: Engine | None = None):
  _init_fts(bind_engine or engine)


__all__ = [
  "DATABASE_URL",
  "SessionLocal",
  "apps_fts",
  "configure_sqlite",
  "engine",
  "get_db",
  "init_db",
  "init_fts",
]
