from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from sqlalchemy import func, select

from . import configs
from .auth import router as auth_router
from .configs import BASE_DIR, CORS_ORIGINS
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

app.add_middleware(
  CORSMiddleware,
  allow_origins=CORS_ORIGINS,
  allow_credentials=False,
  allow_methods=["*"],
  allow_headers=["*"],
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


@app.get("/{full_path:path}", include_in_schema=False)
@app.head("/{full_path:path}", include_in_schema=False)
def serve_web_dashboard(full_path: str) -> FileResponse:
  if full_path == "api" or full_path.startswith("api/"):
    raise HTTPException(status_code=404, detail="Not Found")

  dist_dir = configs.WEB_DIST_DIR.resolve()
  index_file = dist_dir / "index.html"
  if not index_file.is_file():
    raise HTTPException(status_code=404, detail="Not Found")

  if full_path:
    candidate = (dist_dir / full_path).resolve()
    if not candidate.is_relative_to(dist_dir):
      raise HTTPException(status_code=404, detail="Not Found")
    if candidate.is_file():
      return FileResponse(candidate)
    if full_path.startswith("assets/"):
      raise HTTPException(status_code=404, detail="Not Found")

  return FileResponse(index_file)
