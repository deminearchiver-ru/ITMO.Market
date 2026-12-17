from sqlalchemy import Engine, Float, Integer, column, create_engine, event, table, text
from sqlalchemy.orm import sessionmaker

from .models import Base

DATABASE_URL = "sqlite:///./store.db"

engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})


@event.listens_for(engine, "connect")
def configure_sqlite(dbapi_connection, _connection_record):
  cursor = dbapi_connection.cursor()
  cursor.execute("PRAGMA foreign_keys=ON")
  cursor.close()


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
  target_engine = bind_engine or engine
  with target_engine.begin() as conn:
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


apps_fts = table("apps_fts", column("rowid", Integer), column("rank", Float))
