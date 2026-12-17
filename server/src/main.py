from contextlib import asynccontextmanager

from fastapi import FastAPI
from sqlalchemy import func, select

from .auth import router as auth_router
from .configs import BASE_DIR
from .database import SessionLocal, init_db
from .models import Category
from .routers.apps import router as apps_router
from .routers.builds import router as builds_router
from .routers.categories import router as categories_router
from .routers.icon import router as icon_router
from .routers.screenshots import router as screenshots_router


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
