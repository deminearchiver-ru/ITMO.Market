from contextlib import asynccontextmanager

from fastapi import FastAPI
from sqlalchemy import func, select

from src.auth import router as auth_router
from src.configs import BASE_DIR
from src.database import SessionLocal, init_db
from src.models import Category
from src.routers.apps import router as apps_router
from src.routers.builds import router as builds_router
from src.routers.categories import router as categories_router
from src.routers.icon import router as icon_router
from src.routers.screenshots import router as screenshots_router


@asynccontextmanager
async def lifespan(_app: FastAPI):
  (BASE_DIR / "apps").mkdir(exist_ok=True)
  init_db()
  seed_demo_data()
  yield


def seed_demo_data() -> None:
  with SessionLocal() as db:
    if db.scalar(select(func.count(Category.id))):
      return

    categories = [
      Category(name="Финансы", slug="finance"),
      Category(name="Инструменты", slug="tools"),
      Category(name="Игры", slug="games"),
      Category(name="Государственные", slug="government"),
      Category(name="Транспорт", slug="transport"),
    ]
    db.add_all(categories)
    db.commit()


app = FastAPI(
  title="RuStore Showcase API",
  version="1.0.0",
  description="API MVPшного каталога приложений",
  lifespan=lifespan,
)


app.include_router(apps_router, prefix="/api/v1")
app.include_router(builds_router, prefix="/api/v1")
app.include_router(categories_router, prefix="/api/v1")
app.include_router(icon_router, prefix="/api/v1")
app.include_router(screenshots_router, prefix="/api/v1")
app.include_router(auth_router, prefix="/api/v1")


@app.get("/api/v1/health")
def health():
  return {"status": "ok"}
