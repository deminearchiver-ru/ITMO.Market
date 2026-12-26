from collections.abc import Generator
from datetime import UTC, datetime, timedelta
from pathlib import Path
from uuid import UUID, uuid4

import jwt
import numpy as np
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event, inspect, select, text
from sqlalchemy.orm import Session, sessionmaker

from src import auth, main
from src.database import configure_sqlite, get_db, init_db
from src.models import Admin, App, AppBuild, Category
from src.routers import apps as apps_router
from src.routers import builds as builds_router
from src.routers import icon as icon_router
from src.routers import screenshots as screenshots_router
from src.search import vector_search

PNG_BYTES = b"\x89PNG\r\n\x1a\n" + b"\x00" * 32


@pytest.fixture
def test_env(
  tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> Generator[tuple[TestClient, sessionmaker[Session], Path]]:
  db_path = tmp_path / "test.db"
  test_engine = create_engine(f"sqlite:///{db_path}", connect_args={"check_same_thread": False})
  event.listen(test_engine, "connect", configure_sqlite)
  test_session_local = sessionmaker(bind=test_engine, autoflush=False, expire_on_commit=False)

  apps_dir = tmp_path / "apps"
  apps_dir.mkdir()

  monkeypatch.setattr(main, "BASE_DIR", tmp_path)
  monkeypatch.setattr(main, "SessionLocal", test_session_local)
  monkeypatch.setattr(main, "init_db", lambda: init_db(test_engine))
  monkeypatch.setattr(apps_router, "APPS_DIR", apps_dir)
  monkeypatch.setattr(builds_router, "APPS_DIR", apps_dir)
  monkeypatch.setattr(icon_router, "APPS_DIR", apps_dir)
  monkeypatch.setattr(screenshots_router, "APPS_DIR", apps_dir)

  unit_vec = np.zeros(1024, dtype="<f4")
  unit_vec[0] = 1.0
  unit_bytes = unit_vec.tobytes()
  monkeypatch.setattr(vector_search, "get_embedding", lambda _text: unit_bytes)

  def override_get_db() -> Generator[Session]:
    db = test_session_local()
    try:
      yield db
    finally:
      db.close()

  main.app.dependency_overrides[get_db] = override_get_db
  try:
    with TestClient(main.app) as client:
      yield client, test_session_local, apps_dir
  finally:
    main.app.dependency_overrides.clear()
    test_engine.dispose()


def create_admin_headers(
  client: TestClient, session_factory: sessionmaker[Session]
) -> dict[str, str]:
  with session_factory() as db:
    admin = Admin(username="admin", password_hash=auth.hash_password("super-secret-password"))
    db.add(admin)
    db.commit()
    assert isinstance(admin.id, UUID)
    assert admin.id.version == 4

  resp = client.post(
    "/api/v1/auth/login",
    json={"username": "admin", "password": "super-secret-password"},
  )
  assert resp.status_code == 200
  token = resp.json()["access_token"]
  return {"Authorization": f"Bearer {token}"}


def test_all_table_id_columns_are_non_integer_uuid_columns(
  test_env: tuple[TestClient, sessionmaker[Session], Path],
) -> None:
  _, session_factory, _ = test_env
  with session_factory() as db:
    inspector = inspect(db.get_bind())
    for table_name, id_columns in [
      ("categories", ["id"]),
      ("apps", ["id", "category_id"]),
      ("app_builds", ["id", "app_id"]),
      ("app_embeddings", ["app_id"]),
      ("admins", ["id"]),
    ]:
      columns = {col["name"]: col for col in inspector.get_columns(table_name)}
      for col_name in id_columns:
        col_type = str(columns[col_name]["type"]).upper()
        assert "INT" not in col_type, f"{table_name}.{col_name} unexpectedly uses {col_type}"


def test_auth_jwt_accepts_uuid_sub_and_rejects_non_uuid_sub(
  test_env: tuple[TestClient, sessionmaker[Session], Path],
) -> None:
  client, session_factory, _ = test_env
  headers = create_admin_headers(client, session_factory)

  categories = client.get("/api/v1/categories/").json()
  category_id = UUID(categories[0]["id"])
  assert category_id.version == 4

  create_resp = client.post(
    "/api/v1/apps/",
    headers=headers,
    json={
      "name": "AuthTestApp",
      "description_short": "Short",
      "description_full": "Full",
      "age_rating": 0,
      "category_id": str(category_id),
      "developer": "Dev",
      "package_name": "ru.itmo.authtest",
    },
  )
  assert create_resp.status_code == 201

  now = datetime.now(UTC)
  bad_token = jwt.encode(
    {"sub": "123", "iat": now, "exp": now + timedelta(minutes=5)},
    auth.JWT_SECRET,
    algorithm=auth.JWT_ALGORITHM,
  )
  bad_resp = client.post(
    "/api/v1/apps/",
    headers={"Authorization": f"Bearer {bad_token}"},
    json={
      "name": "ShouldFail",
      "description_short": "Short",
      "description_full": "Full",
      "age_rating": 0,
      "category_id": str(category_id),
      "developer": "Dev",
      "package_name": "ru.itmo.shouldfail",
    },
  )
  assert bad_resp.status_code == 401


def test_apps_crud_fts5_search_and_ordering_with_uuid(
  test_env: tuple[TestClient, sessionmaker[Session], Path],
) -> None:
  client, session_factory, _ = test_env
  headers = create_admin_headers(client, session_factory)

  categories = client.get("/api/v1/categories/").json()
  assert len(categories) == 5
  for cat in categories:
    assert UUID(cat["id"]).version == 4

  tools_cat = next(cat for cat in categories if cat["slug"] == "tools")

  app1 = client.post(
    "/api/v1/apps/",
    headers=headers,
    json={
      "name": "SuperCalc",
      "description_short": "Fast scientific calculator",
      "description_full": "Full calculator description",
      "age_rating": 0,
      "category_id": tools_cat["id"],
      "developer": "ITMO",
      "package_name": "ru.itmo.supercalc",
    },
  )
  assert app1.status_code == 201
  app1_data = app1.json()
  app1_id = UUID(app1_data["id"])
  assert app1_id.version == 4
  assert UUID(app1_data["category_id"]) == UUID(tools_cat["id"])

  app2 = client.post(
    "/api/v1/apps/",
    headers=headers,
    json={
      "name": "QuickNotes",
      "description_short": "Lightweight markdown notes",
      "description_full": "Take notes fast",
      "age_rating": 6,
      "category_id": tools_cat["id"],
      "developer": "ITMO",
      "package_name": "ru.itmo.quicknotes",
    },
  )
  assert app2.status_code == 201
  app2_id = UUID(app2.json()["id"])
  assert app2_id.version == 4

  # Verify default ordering is newest first (created_at desc), not random UUID order.
  with session_factory() as db:
    older = db.get(App, app1_id)
    newer = db.get(App, app2_id)
    assert older is not None and newer is not None
    older.created_at = datetime(2026, 1, 1, tzinfo=UTC)
    newer.created_at = datetime(2026, 1, 2, tzinfo=UTC)
    db.commit()

  list_resp = client.get("/api/v1/apps/", params={"category": "tools"})
  assert list_resp.status_code == 200
  assert [item["id"] for item in list_resp.json()["items"]] == [str(app2_id), str(app1_id)]

  # Verify FTS5 search on insert.
  search_resp = client.get(
    "/api/v1/apps/",
    params={"category": "tools", "search": "calculator", "vector": "false"},
  )
  assert search_resp.status_code == 200
  assert [item["id"] for item in search_resp.json()["items"]] == [str(app1_id)]

  # Verify FTS5 update trigger.
  patch_resp = client.patch(
    f"/api/v1/apps/{app1_id}",
    headers=headers,
    json={"description_short": "Offline graph plotter", "description_full": "Plot equations"},
  )
  assert patch_resp.status_code == 200

  assert (
    client.get("/api/v1/apps/", params={"search": "calculator", "vector": "false"}).json()["total"]
    == 0
  )
  plotter_resp = client.get("/api/v1/apps/", params={"search": "plotter", "vector": "false"})
  assert [item["id"] for item in plotter_resp.json()["items"]] == [str(app1_id)]

  # Verify invalid UUID -> 422 and unknown UUID -> 404.
  assert client.get("/api/v1/apps/not-a-uuid").status_code == 422
  assert client.get(f"/api/v1/apps/{uuid4()}").status_code == 404

  # Verify delete removes app and FTS5 entry cleanly.
  assert client.delete(f"/api/v1/apps/{app1_id}", headers=headers).status_code == 204
  assert (
    client.get("/api/v1/apps/", params={"search": "plotter", "vector": "false"}).json()["total"]
    == 0
  )

  with session_factory() as db:
    db.execute(text("INSERT INTO apps_fts(apps_fts) VALUES ('integrity-check')"))
    categories_after = db.scalars(select(Category)).all()
    assert all(cat.id.version == 4 for cat in categories_after)


def test_builds_icon_and_screenshots_with_uuid_ids(
  test_env: tuple[TestClient, sessionmaker[Session], Path],
) -> None:
  client, session_factory, apps_dir = test_env
  headers = create_admin_headers(client, session_factory)

  category_id = client.get("/api/v1/categories/").json()[0]["id"]
  app_data = client.post(
    "/api/v1/apps/",
    headers=headers,
    json={
      "name": "MediaApp",
      "description_short": "Media",
      "description_full": "Media full",
      "age_rating": 12,
      "category_id": category_id,
      "developer": "ITMO",
      "package_name": "ru.itmo.mediaapp",
    },
  ).json()
  app_id = app_data["id"]

  # Builds upload, get, list, download, delete.
  build_v1 = client.post(
    f"/api/v1/builds/apps/{app_id}",
    headers=headers,
    data={"version_name": "1.0.0", "version_code": "1", "architecture": "arm64-v8a"},
    files={"file": ("app.apk", b"apk-v1", "application/vnd.android.package-archive")},
  )
  assert build_v1.status_code == 200
  build_v1_id = UUID(build_v1.json()["id"])
  assert build_v1_id.version == 4
  assert build_v1.json()["app_id"] == app_id

  build_v2 = client.post(
    f"/api/v1/builds/apps/{app_id}",
    headers=headers,
    data={"version_name": "2.0.0", "version_code": "2", "architecture": "arm64-v8a"},
    files={"file": ("app.apk", b"apk-v2", "application/vnd.android.package-archive")},
  )
  assert build_v2.status_code == 200
  build_v2_id = UUID(build_v2.json()["id"])
  assert build_v2_id.version == 4

  assert client.get(f"/api/v1/builds/{build_v1_id}").status_code == 200
  assert client.get(f"/api/v1/builds/app/{app_id}").status_code == 404
  latest_resp = client.get(f"/api/v1/builds/apps/{app_id}", params={"only_latest": "true"})
  assert latest_resp.status_code == 200
  latest = latest_resp.json()
  assert [item["id"] for item in latest["items"]] == [str(build_v2_id)]

  dl = client.get(f"/api/v1/builds/{build_v2_id}/download")
  assert dl.status_code == 200
  assert dl.content == b"apk-v2"

  assert client.delete(f"/api/v1/builds/{build_v1_id}", headers=headers).status_code == 200
  assert client.get(f"/api/v1/builds/{build_v1_id}").status_code == 404

  # Icon upload, download, delete.
  assert (
    client.put(
      f"/api/v1/apps/{app_id}/icon/",
      headers=headers,
      files={"file": ("icon.png", PNG_BYTES, "image/png")},
    ).status_code
    == 204
  )
  assert client.get(f"/api/v1/apps/{app_id}/icon/").content == PNG_BYTES
  assert client.delete(f"/api/v1/apps/{app_id}/icon/", headers=headers).status_code == 204
  assert client.get(f"/api/v1/apps/{app_id}/icon/").status_code == 404

  # Screenshots upload, list, download, delete.
  s0 = client.post(
    f"/api/v1/apps/{app_id}/screenshots/",
    headers=headers,
    files={"file": ("0.png", PNG_BYTES, "image/png")},
  )
  assert s0.status_code == 201 and s0.json() == 0
  urls = client.get(f"/api/v1/apps/{app_id}/screenshots/").json()
  assert urls == [f"api/v1/apps/{app_id}/screenshots/0"]
  assert client.get(f"/api/v1/apps/{app_id}/screenshots/0").content == PNG_BYTES
  assert client.delete(f"/api/v1/apps/{app_id}/screenshots/0", headers=headers).status_code == 204
  assert client.get(f"/api/v1/apps/{app_id}/screenshots/").json() == []

  # Deleting app cascades DB builds and removes UUID app asset directory.
  assert (apps_dir / app_id).is_dir()
  assert client.delete(f"/api/v1/apps/{app_id}", headers=headers).status_code == 204
  assert not (apps_dir / app_id).exists()
  with session_factory() as db:
    assert db.get(AppBuild, build_v2_id) is None
