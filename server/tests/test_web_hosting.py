from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from src import configs, main


def test_cors_allows_vps_and_local_dashboard_origins() -> None:
  client = TestClient(main.app)
  origin = "http://45.88.177.236:4173"

  preflight = client.options(
    "/api/v1/apps/",
    headers={
      "Origin": origin,
      "Access-Control-Request-Method": "POST",
      "Access-Control-Request-Headers": "authorization,content-type",
    },
  )
  assert preflight.status_code == 200
  assert preflight.headers.get("access-control-allow-origin") == "*"
  allow_headers = preflight.headers.get("access-control-allow-headers", "").lower()
  assert "authorization" in allow_headers
  assert "content-type" in allow_headers

  health = client.get("/api/v1/health", headers={"Origin": origin})
  assert health.status_code == 200
  assert health.json() == {"status": "ok"}
  assert health.headers.get("access-control-allow-origin") == "*"


def test_serves_built_spa_and_preserves_api_and_docs_routes(
  tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
  dist_dir = tmp_path / "dist"
  assets_dir = dist_dir / "assets"
  assets_dir.mkdir(parents=True)
  (dist_dir / "index.html").write_text("<!doctype html><div id='root'></div>", encoding="utf-8")
  (assets_dir / "index.js").write_text("console.log('ok');", encoding="utf-8")
  (tmp_path / "secret.txt").write_text("do-not-leak", encoding="utf-8")

  monkeypatch.setattr(configs, "WEB_DIST_DIR", dist_dir)
  client = TestClient(main.app)

  # SPA root and client-side routes fall back to index.html.
  for route in ("/", "/login", "/apps", "/apps/new", "/apps/123/edit"):
    resp = client.get(route)
    assert resp.status_code == 200
    assert "text/html" in resp.headers["content-type"]
    assert "<div id='root'></div>" in resp.text

  assert client.head("/").status_code == 200

  # Built static assets are served directly; missing assets return 404.
  asset = client.get("/assets/index.js")
  assert asset.status_code == 200
  assert "console.log('ok');" in asset.text
  assert client.get("/assets/missing.js").status_code == 404

  # API routes and FastAPI docs continue to work without interference.
  assert client.get("/api/v1/health").json() == {"status": "ok"}
  missing_api = client.get("/api/v1/does-not-exist")
  assert missing_api.status_code == 404
  assert missing_api.json() == {"detail": "Not Found"}
  assert client.get("/docs").status_code == 200
  assert client.get("/openapi.json").status_code == 200

  # Path traversal outside dist_dir is blocked.
  traversal = client.get("/..%2Fsecret.txt")
  assert traversal.status_code == 404


def test_returns_404_when_web_dist_is_not_built(
  tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
  monkeypatch.setattr(configs, "WEB_DIST_DIR", tmp_path / "missing-dist")
  client = TestClient(main.app)

  assert client.get("/").status_code == 404
  assert client.get("/api/v1/health").status_code == 200
