# ITMO.Market Admin Dashboard

React + Vite + Ant Design admin panel for managing apps, icons, screenshots, and APK builds on the ITMO.Market FastAPI server (`http://45.88.177.236:8000`).

## Hosting on the VPS (Recommended — Same Port `:8000`)

The FastAPI server automatically serves the built dashboard from `web/dist` at `http://45.88.177.236:8000` (while keeping `/api/v1/*`, `/docs`, and `/openapi.json` unchanged). No extra port, reverse proxy, or second process is required.

```bash
# 1. Build the static web bundle on the VPS
cd web
npm ci
npm run build

# 2. (First time only) Create an admin account if none exists yet
cd ../server
uv run python -m src.create_admin

# 3. Start (or keep running) the FastAPI server
uv run fastapi run src/main.py --host 0.0.0.0 --port 8000
```

Open `http://45.88.177.236:8000` in a browser and sign in.

> If `web/dist` is placed in a custom directory, point the server to it with `WEB_DIST_DIR=/path/to/dist`.

## Alternative: Standalone Web Process on the VPS (Port `:4173`)

If you prefer running the dashboard as its own Node process alongside the API on the same VPS:

```bash
cd web
npm ci
npm run build
npm run preview -- --host 0.0.0.0 --port 4173
```

`vite preview` binds `0.0.0.0` and proxies `/api/*` to `http://127.0.0.1:8000` automatically (override with `VITE_API_PROXY_TARGET`). Make sure port `4173` (or your chosen `PORT`) is open in the VPS firewall.

## Local Development Against the Live VPS

```bash
cd web
npm install
VITE_API_PROXY_TARGET=http://45.88.177.236:8000 npm run dev
```

Or copy `.env.example` to `.env.local` and set `VITE_API_BASE_URL=http://45.88.177.236:8000` to send browser requests directly to the VPS (CORS is enabled on the server).
