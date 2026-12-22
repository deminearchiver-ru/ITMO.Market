"""Temporary script to seed ITMO.Market backend with fake English ITMO apps and verify it."""

import logging
import shutil
import struct
import zlib
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from uuid import UUID

from fastapi.testclient import TestClient
from sqlalchemy import func, select, text

from src.configs import APPS_DIR
from src.database import SessionLocal, init_db
from src.main import app
from src.models import App, AppBuild, Category

logging.basicConfig(level=logging.INFO, format="%(message)s")
logging.getLogger("httpx").setLevel(logging.WARNING)
logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class BuildSeed:
  version_name: str
  version_code: int
  architecture: str
  size: int


@dataclass(frozen=True)
class AppSeed:
  name: str
  developer: str
  category_slug: str
  age_rating: int
  package_name: str
  description_short: str
  description_full: str
  accent_rgb: tuple[int, int, int]
  secondary_rgb: tuple[int, int, int]
  builds: tuple[BuildSeed, ...]


CATEGORIES: tuple[tuple[str, str], ...] = (
  ("education", "Education"),
  ("tools", "Tools"),
  ("campus", "Campus Life"),
  ("finance", "Finance"),
  ("transport", "Transport"),
  ("games", "Games"),
  ("government", "Government"),
)

APPS: tuple[AppSeed, ...] = (
  AppSeed(
    name="my.ITMO Companion",
    developer="ITMO Digital Lab",
    category_slug="education",
    age_rating=0,
    package_name="ru.itmo.myitmo",
    description_short="Student hub for class schedules, BARS grades, and coursework deadlines.",
    description_full=(
      "my.ITMO Companion brings your entire university workflow into a fast mobile app.\n\n"
      "Key features:\n"
      "- Live weekly timetable synced with Kronverksky, Lomonosova, and Birzhevaya rooms.\n"
      "- Real-time BARS point breakdown and GPA projections before session week.\n"
      "- Smart reminders for lab submissions, elective registration, and exam slots."
    ),
    accent_rgb=(25, 70, 186),
    secondary_rgb=(236, 11, 67),
    builds=(
      BuildSeed("3.4.0", 340, "arm64-v8a", 28_450_120),
      BuildSeed("3.4.0", 340, "armeabi-v7a", 25_110_400),
      BuildSeed("3.3.2", 332, "arm64-v8a", 27_980_000),
    ),
  ),
  AppSeed(
    name="ITMO ICPC Arena",
    developer="ITMO Algorithms Lab",
    category_slug="education",
    age_rating=6,
    package_name="ru.itmo.icpc.arena",
    description_short="Competitive programming drills and virtual contests inspired by 7x ICPC champions.",
    description_full=(
      "Sharpen your algorithmic thinking with problem sets curated by ITMO coaches and alumni.\n\n"
      "Key features:\n"
      "- Offline-ready algorithm flashcards covering graphs, dynamic programming, and flows.\n"
      "- Timed 5-hour virtual ICPC team contests with live scoreboard replay.\n"
      "- Complexity cheat sheets and annotated editorials in clear English."
    ),
    accent_rgb=(17, 24, 39),
    secondary_rgb=(56, 189, 248),
    builds=(
      BuildSeed("2.1.0", 210, "arm64-v8a", 34_220_800),
      BuildSeed("2.0.5", 205, "arm64-v8a", 33_100_000),
      BuildSeed("2.1.0", 210, "universal", 41_800_512),
    ),
  ),
  AppSeed(
    name="ITMO Open Lectures",
    developer="ITMO Open Education",
    category_slug="education",
    age_rating=0,
    package_name="ru.itmo.lectures",
    description_short="Stream photonics, AI, and robotics lectures from ITMO faculties anywhere.",
    description_full=(
      "Explore hundreds of open university seminars, faculty workshops, and guest talks.\n\n"
      "Key features:\n"
      "- Searchable English transcripts and timestamped slide chapters.\n"
      "- Download audio-only lecture tracks for your Saint Petersburg metro commute.\n"
      "- Curated playlists on machine learning, quantum photonics, and bioinformatics."
    ),
    accent_rgb=(91, 33, 182),
    secondary_rgb=(244, 114, 182),
    builds=(
      BuildSeed("1.8.0", 180, "arm64-v8a", 22_640_000),
      BuildSeed("1.7.4", 174, "arm64-v8a", 21_900_320),
    ),
  ),
  AppSeed(
    name="Kronverk Lab Bench",
    developer="Lomonosova Robotics Guild",
    category_slug="tools",
    age_rating=0,
    package_name="ru.itmo.labbench",
    description_short="Electronics calculator, unit converter, and LaTeX formula scanner for lab work.",
    description_full=(
      "Built by engineering students for late-night lab reports and hardware prototyping.\n\n"
      "Key features:\n"
      "- Resistor color decoder, RC filter calculator, and oscilloscope CSV previewer.\n"
      "- Snap handwritten equations and export clean LaTeX snippets.\n"
      "- Built-in SI physical constants and optics wavelength reference tables."
    ),
    accent_rgb=(15, 118, 110),
    secondary_rgb=(251, 191, 36),
    builds=(
      BuildSeed("1.5.2", 152, "arm64-v8a", 19_320_640),
      BuildSeed("1.5.2", 152, "armeabi-v7a", 17_850_112),
      BuildSeed("1.4.0", 140, "arm64-v8a", 18_400_000),
    ),
  ),
  AppSeed(
    name="ITMO Wi-Fi & VPN Helper",
    developer="ITMO NetOps Team",
    category_slug="tools",
    age_rating=0,
    package_name="ru.itmo.nethelper",
    description_short="One-tap Eduroam setup, campus VPN profiles, and cluster SSH status checks.",
    description_full=(
      "Stay seamlessly connected across every ITMO lecture hall, lab, and dormitory.\n\n"
      "Key features:\n"
      "- Automated Eduroam certificate installation with zero manual configuration.\n"
      "- Split-tunnel campus VPN for accessing library journals and GPU compute clusters.\n"
      "- Built-in Wi-Fi signal diagnostics and outage alerts."
    ),
    accent_rgb=(3, 105, 161),
    secondary_rgb=(34, 211, 238),
    builds=(
      BuildSeed("2.0.1", 201, "arm64-v8a", 14_780_000),
      BuildSeed("1.9.0", 190, "arm64-v8a", 14_120_000),
    ),
  ),
  AppSeed(
    name="ITMO Print & Scan",
    developer="ITMO Digital Lab",
    category_slug="tools",
    age_rating=0,
    package_name="ru.itmo.print",
    description_short="Send PDFs to campus print kiosks and scan lab handouts in seconds.",
    description_full=(
      "Skip the USB stick when printing thesis drafts or assignment sheets on campus.\n\n"
      "Key features:\n"
      "- Upload PDFs from your phone and release jobs via QR code at Kronverksky or Lomonosova kiosks.\n"
      "- Automatic page-crop document scanner with whiteboard glare removal.\n"
      "- Check real-time printer paper status and remaining page quota."
    ),
    accent_rgb=(51, 65, 85),
    secondary_rgb=(99, 102, 241),
    builds=(
      BuildSeed("1.3.0", 130, "arm64-v8a", 16_540_800),
      BuildSeed("1.2.1", 121, "arm64-v8a", 15_900_000),
    ),
  ),
  AppSeed(
    name="Kronbars Fit",
    developer="Kronbars Sports Club",
    category_slug="campus",
    age_rating=6,
    package_name="ru.itmo.kronbars.fit",
    description_short="Book ITMO PE sessions, log Kronbars club workouts, and join campus tournaments.",
    description_full=(
      "Train with the ITMO Kronbars community and keep track of every physical education credit.\n\n"
      "Key features:\n"
      "- Reserve slots for climbing, rowing, volleyball, swimming, and gym sessions.\n"
      "- QR check-in attendance log synced with semester PE requirements.\n"
      "- Campus running challenges along Petrogradsky embankment and Elagin Island."
    ),
    accent_rgb=(220, 38, 38),
    secondary_rgb=(251, 146, 60),
    builds=(
      BuildSeed("2.4.0", 240, "arm64-v8a", 31_200_000),
      BuildSeed("2.4.0", 240, "armeabi-v7a", 28_640_000),
      BuildSeed("2.3.1", 231, "arm64-v8a", 30_450_000),
    ),
  ),
  AppSeed(
    name="ITMO Canteen Live",
    developer="ITMO Student Union",
    category_slug="campus",
    age_rating=0,
    package_name="ru.itmo.canteen",
    description_short="Live lunch queue estimates, daily menus, and allergen tags for ITMO dining halls.",
    description_full=(
      "Make the most of your 15-minute break between lectures with live canteen info.\n\n"
      "Key features:\n"
      "- Crowdsourced wait times for Kronverksky, Lomonosova, and Birzhevaya coffee spots.\n"
      "- Daily hot lunch menus with vegetarian, vegan, and allergen filters.\n"
      "- Rate dishes of the day and save your favorite student meal combos."
    ),
    accent_rgb=(217, 119, 6),
    secondary_rgb=(253, 224, 71),
    builds=(
      BuildSeed("1.6.0", 160, "arm64-v8a", 18_910_000),
      BuildSeed("1.5.0", 150, "arm64-v8a", 18_100_000),
    ),
  ),
  AppSeed(
    name="ITMO Stipend Wallet",
    developer="ITMO Student FinTech",
    category_slug="finance",
    age_rating=12,
    package_name="ru.itmo.stipend",
    description_short="Track academic scholarships, project grants, and Saint Petersburg student discounts.",
    description_full=(
      "Stay on top of your university budget from first semester to graduation.\n\n"
      "Key features:\n"
      "- Forecast monthly academic and enhanced research scholarship payouts.\n"
      "- Organize hackathon prize grants and tuition payment reminders.\n"
      "- Discover verified student discounts at cafes, bookstores, and museums near campus."
    ),
    accent_rgb=(21, 128, 61),
    secondary_rgb=(52, 211, 153),
    builds=(
      BuildSeed("2.2.0", 220, "arm64-v8a", 24_700_000),
      BuildSeed("2.1.3", 213, "arm64-v8a", 23_980_000),
    ),
  ),
  AppSeed(
    name="DormSplit Vyazma",
    developer="Vyazemsky Dev Collective",
    category_slug="finance",
    age_rating=12,
    package_name="ru.itmo.dormsplit",
    description_short="Split shared groceries, water deliveries, and dorm room expenses effortlessly.",
    description_full=(
      "Designed by ITMO dormitory residents to keep roommate finances fair and transparent.\n\n"
      "Key features:\n"
      "- Scan supermarket receipts and assign items across roommates in seconds.\n"
      "- Automatic debt simplification so fewer transfers are needed each month.\n"
      "- Shared chore and drinking-water bottle rotation schedule."
    ),
    accent_rgb=(5, 150, 105),
    secondary_rgb=(163, 230, 53),
    builds=(
      BuildSeed("1.4.1", 141, "arm64-v8a", 15_430_000),
      BuildSeed("1.4.1", 141, "universal", 19_800_000),
      BuildSeed("1.3.0", 130, "arm64-v8a", 14_900_000),
    ),
  ),
  AppSeed(
    name="ITMO Campus Navigator",
    developer="ITMO GeoLab",
    category_slug="transport",
    age_rating=0,
    package_name="ru.itmo.navigator",
    description_short="Indoor floor maps and step-by-step room routing across all ITMO buildings.",
    description_full=(
      "Never get lost looking for an auditorium on the first week of semester again.\n\n"
      "Key features:\n"
      "- Detailed indoor floor plans for Kronverksky 49, Lomonosova 9, and Birzhevaya Line 14.\n"
      "- Fast room number search with elevator and accessible route options.\n"
      "- Walking directions between buildings, coworking hubs, and nearest metro exits."
    ),
    accent_rgb=(37, 99, 235),
    secondary_rgb=(96, 165, 250),
    builds=(
      BuildSeed("3.0.0", 300, "arm64-v8a", 46_820_000),
      BuildSeed("3.0.0", 300, "armeabi-v7a", 42_500_000),
      BuildSeed("2.9.1", 291, "arm64-v8a", 45_100_000),
    ),
  ),
  AppSeed(
    name="Neva Shuttle & Metro",
    developer="ITMO Campus Mobility",
    category_slug="transport",
    age_rating=0,
    package_name="ru.itmo.commute",
    description_short="Transit planner timed to ITMO class bells, metro lines, and bridge openings.",
    description_full=(
      "Plan reliable routes between dormitories, ITMO campuses, and downtown Saint Petersburg.\n\n"
      "Key features:\n"
      "- Departure alerts synced with your first morning lecture.\n"
      "- Live metro transfer tips for Gorkovskaya, Sportivnaya, and Vladimirskaya stations.\n"
      "- Seasonal Neva drawbridge opening timetable for late-night hackathon returns."
    ),
    accent_rgb=(14, 116, 144),
    secondary_rgb=(125, 211, 252),
    builds=(
      BuildSeed("1.9.4", 194, "arm64-v8a", 26_150_000),
      BuildSeed("1.8.9", 189, "arm64-v8a", 25_600_000),
    ),
  ),
  AppSeed(
    name="Bars Runner: Session Survival",
    developer="Kronbars Interactive",
    category_slug="games",
    age_rating=6,
    package_name="ru.itmo.games.barsrunner",
    description_short="Arcade endless runner where you sprint through corridors to earn 60 BARS points.",
    description_full=(
      "Play as the energetic ITMO snow leopard racing across campus before the finals deadline!\n\n"
      "Key features:\n"
      "- Dodge flying bug reports, collect coffee boosts, and grab bonus lab points.\n"
      "- Unlock pixel-art stages inspired by Kronverksky courtyard and Vyazma dorms.\n"
      "- Weekly university-wide high score leaderboard and offline play."
    ),
    accent_rgb=(192, 38, 211),
    secondary_rgb=(250, 204, 21),
    builds=(
      BuildSeed("1.7.0", 170, "arm64-v8a", 64_320_000),
      BuildSeed("1.7.0", 170, "armeabi-v7a", 58_900_000),
      BuildSeed("1.6.2", 162, "arm64-v8a", 62_100_000),
    ),
  ),
  AppSeed(
    name="Kronverk Tower Defense",
    developer="ITMO GameDev Club",
    category_slug="games",
    age_rating=12,
    package_name="ru.itmo.games.kronverktd",
    description_short="Tactical tower defense on Petrogradsky Island using laser photonics turrets.",
    description_full=(
      "Defend the digital campus against waves of rogue bots and syntax gremlins.\n\n"
      "Key features:\n"
      "- Upgrade quantum photonics beams, neural-net slow fields, and autonomous rover drones.\n"
      "- 24 handcrafted maps modeled after Saint Petersburg bridges and university courtyards.\n"
      "- Sandbox wave editor to challenge your classmates."
    ),
    accent_rgb=(79, 70, 229),
    secondary_rgb=(244, 63, 94),
    builds=(
      BuildSeed("1.2.0", 120, "arm64-v8a", 82_400_000),
      BuildSeed("1.1.0", 110, "arm64-v8a", 79_850_000),
    ),
  ),
  AppSeed(
    name="ITMO Student Docs & Pass",
    developer="ITMO Administrative Services",
    category_slug="government",
    age_rating=12,
    package_name="ru.itmo.studentpass",
    description_short="Request enrollment certificates, track digital campus passes, and book office visits.",
    description_full=(
      "Handle university paperwork without standing in hallway queues.\n\n"
      "Key features:\n"
      "- Request official student status certificates and transcript extracts online.\n"
      "- Digital campus turnstile pass status and replacement requests.\n"
      "- Step-by-step reminders for international student registration and renewal dates."
    ),
    accent_rgb=(30, 58, 138),
    secondary_rgb=(147, 197, 253),
    builds=(
      BuildSeed("2.5.0", 250, "arm64-v8a", 21_480_000),
      BuildSeed("2.4.2", 242, "arm64-v8a", 20_920_000),
    ),
  ),
  AppSeed(
    name="Saint-P Student Services",
    developer="ITMO Student Union",
    category_slug="government",
    age_rating=12,
    package_name="ru.itmo.spbservices",
    description_short="Guides for student transit cards, clinic registration, and city scholarship portals.",
    description_full=(
      "Everything a new student in Saint Petersburg needs to navigate municipal services.\n\n"
      "Key features:\n"
      "- Clear English checklists for Podorozhnik student transit cards and library passes.\n"
      "- Interactive map of student clinics, MFC offices, and university support desks.\n"
      "- Deadline tracker for city-level academic competitions and municipal grants."
    ),
    accent_rgb=(185, 28, 28),
    secondary_rgb=(96, 165, 250),
    builds=(
      BuildSeed("1.4.0", 140, "arm64-v8a", 17_620_000),
      BuildSeed("1.3.2", 132, "arm64-v8a", 17_110_000),
    ),
  ),
)


def _png_chunk(chunk_type: bytes, data: bytes) -> bytes:
  crc = zlib.crc32(chunk_type + data) & 0xFFFFFFFF
  return struct.pack(">I", len(data)) + chunk_type + data + struct.pack(">I", crc)


def _encode_rgb_png(width: int, height: int, rows: list[bytes]) -> bytes:
  raw = b"".join(b"\x00" + row for row in rows)
  ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
  return (
    b"\x89PNG\r\n\x1a\n"
    + _png_chunk(b"IHDR", ihdr)
    + _png_chunk(b"IDAT", zlib.compress(raw, level=6))
    + _png_chunk(b"IEND", b"")
  )


def _blend(c1: tuple[int, int, int], c2: tuple[int, int, int], t: float) -> tuple[int, int, int]:
  return (
    int(c1[0] + (c2[0] - c1[0]) * t),
    int(c1[1] + (c2[1] - c1[1]) * t),
    int(c1[2] + (c2[2] - c1[2]) * t),
  )


def generate_icon_png(
  accent: tuple[int, int, int],
  secondary: tuple[int, int, int],
  variant: int,
  size: int = 192,
) -> bytes:
  cx = cy = size / 2.0
  outer_r2 = (size * 0.34) ** 2
  inner_r2 = (size * 0.17) ** 2
  rows: list[bytes] = []
  for y in range(size):
    row = bytearray(size * 3)
    ty = y / (size - 1)
    bg = _blend(accent, secondary, ty * 0.65)
    dy = y - cy
    dy2 = dy * dy
    for x in range(size):
      dx = x - cx
      dist2 = dx * dx + dy2
      if variant % 3 == 0:
        in_shape = inner_r2 <= dist2 <= outer_r2
      elif variant % 3 == 1:
        in_shape = abs(dx) + abs(dy) <= size * 0.34 and abs(dx) + abs(dy) >= size * 0.16
      else:
        in_shape = (
          max(abs(dx), abs(dy)) <= size * 0.30 and max(abs(dx), abs(dy)) >= size * 0.15
        ) or dist2 <= (size * 0.08) ** 2
      r, g, b = (255, 255, 255) if in_shape else bg
      idx = x * 3
      row[idx] = r
      row[idx + 1] = g
      row[idx + 2] = b
    rows.append(bytes(row))
  return _encode_rgb_png(size, size, rows)


def generate_screenshot_png(
  accent: tuple[int, int, int],
  secondary: tuple[int, int, int],
  screen_index: int,
  width: int = 360,
  height: int = 640,
) -> bytes:
  bg = (244, 246, 250)
  card = (255, 255, 255)
  muted = (224, 230, 240)
  header_color = accent if screen_index % 2 == 0 else secondary
  hero_color = _blend(accent, secondary, 0.25 * (screen_index + 1))

  rows: list[bytes] = []
  for y in range(height):
    if y < 88:
      pixel = header_color
      rows.append(bytes(pixel) * width)
    elif 112 <= y < 268:
      row = bytearray(bytes(bg) * width)
      bar = bytes(hero_color) * (width - 48)
      row[24 * 3 : (width - 24) * 3] = bar
      rows.append(bytes(row))
    elif (292 <= y < 388) or (412 <= y < 508) or (532 <= y < 604):
      row = bytearray(bytes(bg) * width)
      card_fill = bytes(card) * (width - 48)
      row[24 * 3 : (width - 24) * 3] = card_fill
      local_y = y - (292 if y < 388 else 412 if y < 508 else 532)
      if 18 <= local_y < 34:
        stripe_w = 150 + (screen_index * 25)
        row[44 * 3 : (44 + stripe_w) * 3] = bytes(accent) * stripe_w
      elif 48 <= local_y < 62:
        row[44 * 3 : (width - 64) * 3] = bytes(muted) * (width - 108)
      rows.append(bytes(row))
    else:
      rows.append(bytes(bg) * width)
  return _encode_rgb_png(width, height, rows)


def make_placeholder_apk(package_name: str, version_name: str, architecture: str) -> bytes:
  return (
    f"ITMO.Market placeholder APK (not an installable package)\n"
    f"package={package_name}\n"
    f"version={version_name}\n"
    f"arch={architecture}\n"
  ).encode()


def seed_database() -> dict[str, UUID]:
  init_db()
  APPS_DIR.mkdir(parents=True, exist_ok=True)

  seeded_app_ids: dict[str, UUID] = {}

  with SessionLocal() as db:
    category_by_slug: dict[str, Category] = {}
    for slug, name in CATEGORIES:
      category = db.scalar(select(Category).where(Category.slug == slug))
      if category is None:
        category = Category(name=name, slug=slug)
        db.add(category)
      else:
        category.name = name
      category_by_slug[slug] = category
    db.flush()

    base_time = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)
    for index, seed in enumerate(APPS):
      category = category_by_slug[seed.category_slug]
      created_at = base_time + timedelta(days=index)

      existing = db.scalar(select(App).where(App.package_name == seed.package_name))
      if existing is not None:
        old_dir = APPS_DIR / str(existing.id)
        shutil.rmtree(old_dir, ignore_errors=True)
        db.delete(existing)
        db.flush()

      app_row = App(
        name=seed.name,
        developer=seed.developer,
        description_short=seed.description_short,
        description_full=seed.description_full,
        age_rating=seed.age_rating,
        package_name=seed.package_name,
        category_id=category.id,
        created_at=created_at,
      )
      db.add(app_row)
      db.flush()

      app_dir = APPS_DIR / str(app_row.id)
      apks_dir = app_dir / "apks"
      screenshots_dir = app_dir / "screenshots"
      apks_dir.mkdir(parents=True, exist_ok=True)
      screenshots_dir.mkdir(parents=True, exist_ok=True)

      (app_dir / "icon.png").write_bytes(
        generate_icon_png(seed.accent_rgb, seed.secondary_rgb, variant=index)
      )

      for shot_idx in range(3):
        (screenshots_dir / f"{shot_idx}.png").write_bytes(
          generate_screenshot_png(seed.accent_rgb, seed.secondary_rgb, screen_index=shot_idx)
        )

      for build_offset, build_seed in enumerate(seed.builds):
        filename = f"{build_seed.version_name}-{build_seed.architecture}.apk"
        (apks_dir / filename).write_bytes(
          make_placeholder_apk(seed.package_name, build_seed.version_name, build_seed.architecture)
        )
        db.add(
          AppBuild(
            app_id=app_row.id,
            version_name=build_seed.version_name,
            version_code=build_seed.version_code,
            architecture=build_seed.architecture,
            filename=filename,
            size=build_seed.size,
            created_at=created_at + timedelta(hours=build_offset * 6),
          )
        )

      seeded_app_ids[seed.package_name] = app_row.id

    db.commit()

  logger.info("Seeded %d categories and %d ITMO apps.", len(CATEGORIES), len(APPS))
  return seeded_app_ids


def verify_seeded_database(seeded_app_ids: dict[str, UUID]) -> None:
  expected_app_count = len(APPS)
  expected_build_count = sum(len(seed.builds) for seed in APPS)

  with SessionLocal() as db:
    cat_count = db.scalar(select(func.count(Category.id)))
    app_count = db.scalar(select(func.count(App.id)))
    build_count = db.scalar(select(func.count(AppBuild.id)))

    assert cat_count == len(CATEGORIES), f"Expected {len(CATEGORIES)} categories, got {cat_count}"
    assert app_count == expected_app_count, f"Expected {expected_app_count} apps, got {app_count}"
    assert build_count == expected_build_count, (
      f"Expected {expected_build_count} builds, got {build_count}"
    )

    for cat in db.scalars(select(Category)).all():
      assert cat.id.version == 4

    for app_row in db.scalars(select(App)).all():
      assert app_row.id.version == 4
      assert app_row.category_id.version == 4

    for build_row in db.scalars(select(AppBuild)).all():
      assert build_row.id.version == 4
      assert build_row.app_id.version == 4

    db.execute(text("INSERT INTO apps_fts(apps_fts) VALUES ('integrity-check')"))

  with TestClient(app) as client:
    health = client.get("/api/v1/health")
    assert health.status_code == 200 and health.json() == {"status": "ok"}

    categories_resp = client.get("/api/v1/categories/")
    assert categories_resp.status_code == 200
    categories_data = categories_resp.json()
    assert len(categories_data) == len(CATEGORIES)
    assert sum(cat["apps_count"] for cat in categories_data) == expected_app_count
    assert all(cat["apps_count"] >= 2 for cat in categories_data)

    # Verify paginated listing returns every app without duplicates.
    seen_ids: list[str] = []
    offset = 0
    while True:
      page_resp = client.get("/api/v1/apps/", params={"limit": 5, "offset": offset})
      assert page_resp.status_code == 200
      page = page_resp.json()
      assert page["total"] == expected_app_count
      seen_ids.extend(item["id"] for item in page["items"])
      if page["end"]:
        break
      offset += 5
    assert len(seen_ids) == expected_app_count
    assert len(set(seen_ids)) == expected_app_count
    assert seen_ids[0] == str(seeded_app_ids[APPS[-1].package_name])

    # Verify category filtering.
    for slug, _ in CATEGORIES:
      expected_for_cat = sum(1 for seed in APPS if seed.category_slug == slug)
      cat_apps = client.get("/api/v1/apps/", params={"category": slug}).json()
      assert cat_apps["total"] == expected_for_cat

    # Verify FTS5 full-text search across English ITMO metadata.
    search_checks = {
      "ICPC": "ru.itmo.icpc.arena",
      "photonics": "ru.itmo.lectures",
      "Eduroam": "ru.itmo.nethelper",
      "Kronbars": "ru.itmo.kronbars.fit",
      "dormitory": "ru.itmo.dormsplit",
      "Podorozhnik": "ru.itmo.spbservices",
    }
    for term, expected_pkg in search_checks.items():
      res = client.get("/api/v1/apps/", params={"search": term})
      assert res.status_code == 200
      packages = {item["package_name"] for item in res.json()["items"]}
      assert expected_pkg in packages, f"Expected {expected_pkg} when searching '{term}'"

    # Verify detail, icon, screenshots, and builds endpoints for every seeded app.
    for seed in APPS:
      app_id = seeded_app_ids[seed.package_name]

      detail = client.get(f"/api/v1/apps/{app_id}")
      assert detail.status_code == 200
      assert detail.json()["name"] == seed.name

      icon = client.get(f"/api/v1/apps/{app_id}/icon/")
      assert icon.status_code == 200
      assert icon.headers["content-type"] == "image/png"
      assert icon.content.startswith(b"\x89PNG\r\n\x1a\n")

      shots_resp = client.get(f"/api/v1/apps/{app_id}/screenshots/")
      assert shots_resp.status_code == 200
      shots = shots_resp.json()
      assert len(shots) == 3
      for shot_url in shots:
        shot = client.get(f"/{shot_url}")
        assert shot.status_code == 200
        assert shot.headers["content-type"] == "image/png"
        assert shot.content.startswith(b"\x89PNG\r\n\x1a\n")

      builds_resp = client.get(f"/api/v1/builds/apps/{app_id}")
      assert builds_resp.status_code == 200
      builds = builds_resp.json()
      assert builds["total"] == len(seed.builds)

      latest_resp = client.get(f"/api/v1/builds/apps/{app_id}", params={"only_latest": "true"})
      assert latest_resp.status_code == 200
      expected_arches = {b.architecture for b in seed.builds}
      assert latest_resp.json()["total"] == len(expected_arches)

      first_build_id = builds["items"][0]["id"]
      dl = client.get(f"/api/v1/builds/{first_build_id}/download")
      assert dl.status_code == 200
      assert dl.headers["content-type"] == "application/vnd.android.package-archive"
      assert seed.package_name.encode() in dl.content

  logger.info(
    "Verification passed: %d categories, %d apps, %d builds, icons, screenshots, and FTS5 OK.",
    len(CATEGORIES),
    expected_app_count,
    expected_build_count,
  )


def main() -> None:
  seeded_app_ids = seed_database()
  verify_seeded_database(seeded_app_ids)


if __name__ == "__main__":
  main()
