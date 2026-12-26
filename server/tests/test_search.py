from collections.abc import Generator
from pathlib import Path
from uuid import UUID

import numpy as np
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.orm import Session, sessionmaker

from src import auth, main
from src.database import configure_sqlite, get_db, init_db
from src.models import Admin, AppEmbedding
from src.routers import apps as apps_router
from src.search import vector_search

TOPIC_AXES: dict[int, tuple[str, ...]] = {
  0: ("навигатор", "карт", "аудитор", "маршрут", "корпус"),
  1: ("стипенд", "бюджет", "деньг", "финанс", "кошелек"),
  2: ("игр", "раннер", "башн", "аркад", "босс"),
  3: ("расписан", "лекц", "учеб", "экзамен", "барс"),
}


def fake_embedding(text: str) -> bytes:
  lower = text.lower()
  vec = np.zeros(1024, dtype=np.float32)
  for axis, keywords in TOPIC_AXES.items():
    score = sum(1.0 for kw in keywords if kw in lower)
    if score:
      vec[axis] = score
  if not np.any(vec):
    vec[10] = 1.0
  vec /= np.linalg.norm(vec)
  return vec.astype("<f4").tobytes()


@pytest.fixture
def search_env(
  tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> Generator[tuple[TestClient, sessionmaker[Session], dict[str, str]]]:
  db_path = tmp_path / "search_test.db"
  test_engine = create_engine(f"sqlite:///{db_path}", connect_args={"check_same_thread": False})
  event.listen(test_engine, "connect", configure_sqlite)
  test_session_local = sessionmaker(bind=test_engine, autoflush=False, expire_on_commit=False)

  apps_dir = tmp_path / "apps"
  apps_dir.mkdir()

  monkeypatch.setattr(main, "BASE_DIR", tmp_path)
  monkeypatch.setattr(main, "SessionLocal", test_session_local)
  monkeypatch.setattr(main, "init_db", lambda: init_db(test_engine))
  monkeypatch.setattr(apps_router, "APPS_DIR", apps_dir)
  monkeypatch.setattr(vector_search, "get_embedding", fake_embedding)

  def override_get_db() -> Generator[Session]:
    db = test_session_local()
    try:
      yield db
    finally:
      db.close()

  main.app.dependency_overrides[get_db] = override_get_db
  try:
    with TestClient(main.app) as client:
      with test_session_local() as db:
        db.add(Admin(username="admin", password_hash=auth.hash_password("super-secret-password")))
        db.commit()

      login = client.post(
        "/api/v1/auth/login",
        json={"username": "admin", "password": "super-secret-password"},
      )
      assert login.status_code == 200
      headers = {"Authorization": f"Bearer {login.json()['access_token']}"}
      yield client, test_session_local, headers
  finally:
    main.app.dependency_overrides.clear()
    test_engine.dispose()


def _create_app(
  client: TestClient,
  headers: dict[str, str],
  *,
  name: str,
  short: str,
  full: str,
  category_id: str,
  package_name: str,
) -> dict:
  resp = client.post(
    "/api/v1/apps/",
    headers=headers,
    json={
      "name": name,
      "description_short": short,
      "description_full": full,
      "age_rating": 0,
      "category_id": category_id,
      "developer": "Университет ИТМО",
      "package_name": package_name,
    },
  )
  assert resp.status_code == 201
  return resp.json()


def test_vector_search_ranks_by_cosine_distance_and_filters_category(
  search_env: tuple[TestClient, sessionmaker[Session], dict[str, str]],
) -> None:
  client, session_factory, headers = search_env
  cats = {c["slug"]: c["id"] for c in client.get("/api/v1/categories/").json()}

  nav_app = _create_app(
    client,
    headers,
    name="itmo.map",
    short="Навигатор по корпусам",
    full="Маршруты до любой аудитории",
    category_id=cats["transport"],
    package_name="ru.itmo.map.test",
  )
  fin_app = _create_app(
    client,
    headers,
    name="Стипендия ИТМО",
    short="Учёт бюджета",
    full="Прогноз выплат и финансов",
    category_id=cats["finance"],
    package_name="ru.itmo.fin.test",
  )
  game_app = _create_app(
    client,
    headers,
    name="Барс Раннер",
    short="Аркада",
    full="Защита башни и босс",
    category_id=cats["games"],
    package_name="ru.itmo.game.test",
  )

  # Embeddings are automatically synced on create_app.
  with session_factory() as db:
    for app_data in (nav_app, fin_app, game_app):
      row = db.get(AppEmbedding, UUID(app_data["id"]))
      assert row is not None
      assert row.model_id == vector_search.MODEL_ID
      assert len(row.embedding) == 1024 * 4

  # Query "кошелек и деньги" has no exact FTS5 match with fin_app ("бюджет/финанс/стипендия"),
  # yet vector search (enabled by default) finds ONLY fin_app via sqlite-vec cosine distance.
  assert (
    client.get("/api/v1/apps/", params={"search": "кошелек", "vector": "false"}).json()["total"]
    == 0
  )

  default_vec_resp = client.get(
    "/api/v1/apps/",
    params={"search": "кошелек и деньги"},
  )
  assert default_vec_resp.status_code == 200
  default_vec_data = default_vec_resp.json()
  assert default_vec_data["total"] == 1
  assert [item["id"] for item in default_vec_data["items"]] == [fin_app["id"]]

  vec_resp = client.get(
    "/api/v1/apps/",
    params={"search": "кошелек и деньги", "vector": "true"},
  )
  assert vec_resp.status_code == 200
  vec_data = vec_resp.json()
  assert vec_data["total"] == 1
  assert [item["id"] for item in vec_data["items"]] == [fin_app["id"]]

  # Off-topic query exceeds MAX_DISTANCE cutoff and returns 0 results.
  unrelated = client.get(
    "/api/v1/apps/",
    params={"search": "фотошоп", "vector": "true"},
  )
  assert unrelated.status_code == 200
  assert unrelated.json()["total"] == 0
  assert unrelated.json()["items"] == []

  # Category filtering + pagination with vector=true.
  cat_resp = client.get(
    "/api/v1/apps/",
    params={"search": "как найти карту", "vector": "true", "category": "transport"},
  )
  assert cat_resp.status_code == 200
  assert [item["id"] for item in cat_resp.json()["items"]] == [nav_app["id"]]

  # Mismatched category + vector query returns 0 results.
  wrong_cat = client.get(
    "/api/v1/apps/",
    params={"search": "кошелек", "vector": "true", "category": "games"},
  )
  assert wrong_cat.status_code == 200
  assert wrong_cat.json()["total"] == 0

  empty_page = client.get(
    "/api/v1/apps/",
    params={"search": "кошелек", "vector": "true", "offset": 10},
  )
  assert empty_page.status_code == 200
  assert empty_page.json()["items"] == []
  assert empty_page.json()["end"] is True


def test_embedding_sync_on_update_skip_unchanged_and_cascade_delete(
  search_env: tuple[TestClient, sessionmaker[Session], dict[str, str]],
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  client, session_factory, headers = search_env
  cats = {c["slug"]: c["id"] for c in client.get("/api/v1/categories/").json()}

  calls: list[str] = []

  def counting_embedding(text: str) -> bytes:
    calls.append(text)
    return fake_embedding(text)

  monkeypatch.setattr(vector_search, "get_embedding", counting_embedding)

  created = _create_app(
    client,
    headers,
    name="Мой ИТМО",
    short="Учебный сервис",
    full="Расписание и экзамены",
    category_id=cats["tools"],
    package_name="ru.itmo.sync.test",
  )
  assert len(calls) == 1

  # Updating non-text field (age_rating) keeps same fingerprint -> skips re-embedding.
  patch_same = client.patch(
    f"/api/v1/apps/{created['id']}",
    headers=headers,
    json={"age_rating": 6},
  )
  assert patch_same.status_code == 200
  assert len(calls) == 1

  # Updating description changes fingerprint -> recomputes embedding.
  patch_text = client.patch(
    f"/api/v1/apps/{created['id']}",
    headers=headers,
    json={"description_short": "Навигатор и маршруты по корпусам"},
  )
  assert patch_text.status_code == 200
  assert len(calls) == 2

  # Deleting app cascades to app_embeddings.
  assert client.delete(f"/api/v1/apps/{created['id']}", headers=headers).status_code == 204
  with session_factory() as db:
    assert db.get(AppEmbedding, UUID(created["id"])) is None


def test_fts5_search_and_graceful_fallback_when_embedding_fails(
  search_env: tuple[TestClient, sessionmaker[Session], dict[str, str]],
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  client, session_factory, headers = search_env
  cats = {c["slug"]: c["id"] for c in client.get("/api/v1/categories/").json()}

  def broken_embedding(_text: str) -> bytes:
    raise RuntimeError("HuggingFace unavailable")

  monkeypatch.setattr(vector_search, "get_embedding", broken_embedding)

  # Creating an app succeeds even if embedding generation fails.
  created = _create_app(
    client,
    headers,
    name="Офлайн Сервис",
    short="Учёт зачётки и карт",
    full="Поиск аудитории в корпусах через FTS5",
    category_id=cats["tools"],
    package_name="ru.itmo.offline.test",
  )
  with session_factory() as db:
    assert db.get(AppEmbedding, UUID(created["id"])) is None

  # FTS5 supports Cyrillic ё->е folding, prefix matching, Russian stems, developer, and category.
  for query in (
    "зачетка",
    "учет",
    "карта",
    "карт",
    "аудитория",
    "офлай",
    "инструменты",
    "университет",
    "offline",
  ):
    fts_resp = client.get("/api/v1/apps/", params={"search": query})
    assert fts_resp.status_code == 200
    assert [item["id"] for item in fts_resp.json()["items"]] == [created["id"]], query

  # Punctuation-only FTS5 query and blank vector query both succeed safely.
  assert (
    client.get("/api/v1/apps/", params={"search": "!!!", "vector": "false"}).json()["total"] == 1
  )
  assert (
    client.get("/api/v1/apps/", params={"search": "   ", "vector": "true"}).json()["total"] == 1
  )


def test_vector_search_falls_back_to_fts5_when_query_embedding_fails(
  search_env: tuple[TestClient, sessionmaker[Session], dict[str, str]],
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  client, _, headers = search_env
  cats = {c["slug"]: c["id"] for c in client.get("/api/v1/categories/").json()}

  created = _create_app(
    client,
    headers,
    name="Офлайн Навигатор",
    short="Карты кампуса",
    full="Маршруты по корпусам",
    category_id=cats["transport"],
    package_name="ru.itmo.fallback.test",
  )

  def broken_embedding(_text: str) -> bytes:
    raise RuntimeError("ONNX runtime failure")

  monkeypatch.setattr(vector_search, "get_embedding", broken_embedding)

  resp = client.get("/api/v1/apps/", params={"search": "навигатор"})
  assert resp.status_code == 200
  assert [item["id"] for item in resp.json()["items"]] == [created["id"]]
