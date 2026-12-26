"""Temporary script to seed ITMO.Market backend with real + fake Russian ITMO apps and verify it."""

import hashlib
import logging
import shutil
import struct
import zlib
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path
from uuid import UUID

from fastapi.testclient import TestClient
from sqlalchemy import func, select, text

from src.configs import APPS_DIR
from src.database import SessionLocal, init_db
from src.main import app
from src.models import App, AppBuild, Category
from src.search import vector_search

logging.basicConfig(level=logging.INFO, format="%(message)s")
logging.getLogger("httpx").setLevel(logging.WARNING)
logger = logging.getLogger(__name__)

ASSETS_DIR = Path(__file__).resolve().parent / "assets"


@dataclass(frozen=True)
class BuildSeed:
  version_name: str
  version_code: int
  architecture: str
  size: int


@dataclass(frozen=True)
class RealBuildSeed:
  id: UUID
  version_name: str
  version_code: int
  architecture: str
  filename: str
  size: int
  created_at: datetime


@dataclass(frozen=True)
class RealAppSeed:
  id: UUID
  name: str
  developer: str
  category_slug: str
  age_rating: int
  package_name: str
  description_short: str
  description_full: str
  created_at: datetime
  assets_subdir: str
  builds: tuple[RealBuildSeed, ...]


@dataclass(frozen=True)
class FakeAppSeed:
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
  ("education", "Образование"),
  ("tools", "Инструменты"),
  ("campus", "Кампус"),
  ("finance", "Финансы"),
  ("transport", "Транспорт"),
  ("games", "Игры"),
  ("government", "Государственные"),
)

REAL_APPS: tuple[RealAppSeed, ...] = (
  RealAppSeed(
    id=UUID("2705d43a-3d77-4eb0-b8be-abda621def7a"),
    name="my.itmo",
    developer="Университет ИТМО",
    category_slug="education",
    age_rating=0,
    package_name="ru.ifmo.itmostudents",
    description_short="Официальное мобильное приложение Университета ИТМО",
    description_full=(
      "Приложение my.itmo — это ИТМО в твоем смартфоне.\n\n"
      "С его помощью ты сможешь следить за персональным расписанием, оценками, баллами, "
      "актуальными новостями, подавать электронные заявки и входить в корпуса.\n\n"
      "ЗАЧЁТКА\n"
      "Следи за своими успехами в учёбе, проверяй историю изменений.\n\n"
      "РАСПИСАНИЕ\n"
      "Твоё персональное расписание уже у тебя в кармане. Общие пары группы, твои предметы по "
      "выбору и даже физкультура — всё в одном месте.\n\n"
      "АКТУАЛЬНОЕ\n"
      "Вкладка с самыми свежими новостями, интересными подборками и событиями. Следи за жизнью "
      "университета!\n\n"
      "СЕРВИСЫ\n"
      "Одна вкладка — много возможностей. Выбирай клубы по интересам, заходи в универ по "
      "электронному пропуску, подавай заявки, следи за финансами, заказывай еду, вставай в "
      "очереди, мчи на самокате — перечислять можно долго, лучше попробовать. А сколько ещё "
      "впереди!\n\n"
      "Скачай приложение и будь самым прокачанным вместе с ИТМО."
    ),
    created_at=datetime(2026, 12, 25, 7, 18, 53, 195642, tzinfo=UTC),
    assets_subdir="ru.ifmo.itmostudents",
    builds=(
      RealBuildSeed(
        id=UUID("d34a13f2-585f-4368-9bb4-d41b0471a12c"),
        version_name="4.14.0",
        version_code=1452,
        architecture="arm64-v8a",
        filename="4.14.0-arm64-v8a.apk",
        size=62_823_892,
        created_at=datetime(2026, 12, 25, 7, 18, 54, 0, tzinfo=UTC),
      ),
      RealBuildSeed(
        id=UUID("56d4f9b5-366b-49a0-9e2f-88bf6245cf39"),
        version_name="4.14.0",
        version_code=1452,
        architecture="x86_64",
        filename="4.14.0-x86_64.apk",
        size=64_040_377,
        created_at=datetime(2026, 12, 25, 7, 18, 55, 0, tzinfo=UTC),
      ),
    ),
  ),
  RealAppSeed(
    id=UUID("6143ac74-a7d5-475d-b0a9-ecfdf5e03bc9"),
    name="itmo.map",
    developer="Университет ИТМО",
    category_slug="campus",
    age_rating=0,
    package_name="ru.itmo.campus",
    description_short="Навигатор по корпусам университета ИТМО",
    description_full=(
      "itmo.map\n"
      "Описание\n"
      "Как дойти до нужной аудитории?\n"
      "Где находится студофис?\n"
      "Да кто такой этот ваш ИСУ?\n\n"
      "Ответы как минимум на два из трех вопросов вы найдете в приложении itmo.map.\n"
    ),
    created_at=datetime(2026, 12, 25, 7, 30, 37, 40494, tzinfo=UTC),
    assets_subdir="ru.itmo.campus",
    builds=(
      RealBuildSeed(
        id=UUID("07ff4b32-9d7d-4b00-9346-a142b08205f4"),
        version_name="1.1.2",
        version_code=251,
        architecture="arm64-v8a",
        filename="1.1.2-arm64-v8a.apk",
        size=53_042_529,
        created_at=datetime(2026, 12, 25, 7, 30, 37, 141755, tzinfo=UTC),
      ),
      RealBuildSeed(
        id=UUID("02be766c-9841-4ccf-8a71-17033aaf92ff"),
        version_name="1.1.2",
        version_code=251,
        architecture="x86_64",
        filename="1.1.2-x86_64.apk",
        size=54_390_101,
        created_at=datetime(2026, 12, 25, 7, 30, 38, 0, tzinfo=UTC),
      ),
    ),
  ),
)

FAKE_APPS: tuple[FakeAppSeed, ...] = (
  FakeAppSeed(
    name="Арена ICPC ИТМО",
    developer="Лаборатория алгоритмов ИТМО",
    category_slug="education",
    age_rating=6,
    package_name="ru.itmo.icpc.arena",
    description_short="Тренировки по спортивному программированию и виртуальные контесты от 7-кратных чемпионов ICPC.",
    description_full=(
      "Прокачивайте алгоритмическое мышление на подборках задач от тренеров и выпускников ИТМО.\n\n"
      "Ключевые возможности:\n"
      "- Офлайн-карточки по графам, динамическому программированию, строкам и потокам.\n"
      "- Пятичасовые виртуальные командные контесты ICPC с воспроизведением таблицы результатов.\n"
      "- Шпаргалки по асимптотической сложности и подробные разборы задач на русском языке."
    ),
    accent_rgb=(17, 24, 39),
    secondary_rgb=(56, 189, 248),
    builds=(
      BuildSeed("2.1.0", 210, "arm64-v8a", 34_220_800),
      BuildSeed("2.0.5", 205, "arm64-v8a", 33_100_000),
      BuildSeed("2.1.0", 210, "universal", 41_800_512),
    ),
  ),
  FakeAppSeed(
    name="Открытые лекции ИТМО",
    developer="Открытое образование ИТМО",
    category_slug="education",
    age_rating=0,
    package_name="ru.itmo.lectures",
    description_short="Видеолекции факультетов ИТМО по фотонике, ИИ и робототехнике в любом месте.",
    description_full=(
      "Смотрите сотни открытых университетских семинаров, воркшопов и гостевых выступлений.\n\n"
      "Ключевые возможности:\n"
      "- Текстовые расшифровки с полнотекстовым поиском и таймкодами по слайдам.\n"
      "- Загрузка аудиодорожек лекций для поездок в петербургском метро без интернета.\n"
      "- Тематические подборки по машинному обучению, квантовой фотонике и биоинформатике."
    ),
    accent_rgb=(91, 33, 182),
    secondary_rgb=(244, 114, 182),
    builds=(
      BuildSeed("1.8.0", 180, "arm64-v8a", 22_640_000),
      BuildSeed("1.7.4", 174, "arm64-v8a", 21_900_320),
    ),
  ),
  FakeAppSeed(
    name="Кронверк Лаб",
    developer="Гильдия робототехники на Ломоносова",
    category_slug="tools",
    age_rating=0,
    package_name="ru.itmo.labbench",
    description_short="Калькулятор электроники, конвертер единиц и сканер формул LaTeX для лабораторных.",
    description_full=(
      "Создано студентами инженерных направлений для подготовки отчётов и сборки прототипов.\n\n"
      "Ключевые возможности:\n"
      "- Расшифровка цветовой маркировки резисторов, расчёт RC-фильтров и просмотр CSV с осциллографа.\n"
      "- Распознавание рукописных уравнений и экспорт аккуратных фрагментов в LaTeX.\n"
      "- Встроенный справочник физических констант СИ и таблиц длин волн в оптике."
    ),
    accent_rgb=(15, 118, 110),
    secondary_rgb=(251, 191, 36),
    builds=(
      BuildSeed("1.5.2", 152, "arm64-v8a", 19_320_640),
      BuildSeed("1.5.2", 152, "armeabi-v7a", 17_850_112),
      BuildSeed("1.4.0", 140, "arm64-v8a", 18_400_000),
    ),
  ),
  FakeAppSeed(
    name="ИТМО Wi-Fi и VPN",
    developer="Сетевая команда ИТМО",
    category_slug="tools",
    age_rating=0,
    package_name="ru.itmo.nethelper",
    description_short="Быстрая настройка Eduroam, профили кампусного VPN и проверка статуса кластеров.",
    description_full=(
      "Оставайтесь на связи в любой аудитории, лаборатории и общежитии университета.\n\n"
      "Ключевые возможности:\n"
      "- Автоматическая установка сертификатов Eduroam без ручной настройки параметров.\n"
      "- Кампусный VPN с раздельным туннелированием для доступа к библиотекам и GPU-кластерам.\n"
      "- Встроенная диагностика уровня сигнала Wi-Fi и уведомления о плановых работах."
    ),
    accent_rgb=(3, 105, 161),
    secondary_rgb=(34, 211, 238),
    builds=(
      BuildSeed("2.0.1", 201, "arm64-v8a", 14_780_000),
      BuildSeed("1.9.0", 190, "arm64-v8a", 14_120_000),
    ),
  ),
  FakeAppSeed(
    name="ИТМО Печать и Скан",
    developer="Цифровая лаборатория ИТМО",
    category_slug="tools",
    age_rating=0,
    package_name="ru.itmo.print",
    description_short="Отправка PDF в кампусные принтеры и сканирование методичек за пару секунд.",
    description_full=(
      "Забудьте о флешках при печати черновиков диплома и лабораторных заданий в корпусах.\n\n"
      "Ключевые возможности:\n"
      "- Загрузка PDF со смартфона и выдача печати по QR-коду в киосках на Кронверкском и Ломоносова.\n"
      "- Сканер документов с автоматической обрезкой страниц и удалением бликов с доски.\n"
      "- Проверка наличия бумаги в принтерах и остатка персональной квоты печати."
    ),
    accent_rgb=(51, 65, 85),
    secondary_rgb=(99, 102, 241),
    builds=(
      BuildSeed("1.3.0", 130, "arm64-v8a", 16_540_800),
      BuildSeed("1.2.1", 121, "arm64-v8a", 15_900_000),
    ),
  ),
  FakeAppSeed(
    name="Кронбарс Фит",
    developer="Спортивный клуб «Кронбарс»",
    category_slug="campus",
    age_rating=6,
    package_name="ru.itmo.kronbars.fit",
    description_short="Запись на занятия по физкультуре, тренировки секций Кронбарса и турниры кампуса.",
    description_full=(
      "Тренируйтесь вместе с сообществом «Кронбарс» и удобно отслеживайте баллы за физкультуру.\n\n"
      "Ключевые возможности:\n"
      "- Бронирование слотов на скалолазание, греблю, волейбол, плавание и в тренажёрный зал.\n"
      "- Отметка посещаемости по QR-коду с синхронизацией семестрового зачёта.\n"
      "- Беговые челленджи по Петроградской набережной и Елагину острову."
    ),
    accent_rgb=(220, 38, 38),
    secondary_rgb=(251, 146, 60),
    builds=(
      BuildSeed("2.4.0", 240, "arm64-v8a", 31_200_000),
      BuildSeed("2.4.0", 240, "armeabi-v7a", 28_640_000),
      BuildSeed("2.3.1", 231, "arm64-v8a", 30_450_000),
    ),
  ),
  FakeAppSeed(
    name="Столовые ИТМО Онлайн",
    developer="Студенческий совет ИТМО",
    category_slug="campus",
    age_rating=0,
    package_name="ru.itmo.canteen",
    description_short="Очереди в реальном времени, дневное меню и фильтры аллергенов в столовых ИТМО.",
    description_full=(
      "Успейте пообедать за 15-минутный перерыв между парами с актуальными данными по столовым.\n\n"
      "Ключевые возможности:\n"
      "- Живые оценки очередей в столовых и кофейнях на Кронверкском, Ломоносова и Биржевой.\n"
      "- Ежедневное горячее меню с фильтрами для вегетарианцев, веганов и по аллергенам.\n"
      "- Рейтинг блюд дня и сохранение любимых студенческих комбо-обедов."
    ),
    accent_rgb=(217, 119, 6),
    secondary_rgb=(253, 224, 71),
    builds=(
      BuildSeed("1.6.0", 160, "arm64-v8a", 18_910_000),
      BuildSeed("1.5.0", 150, "arm64-v8a", 18_100_000),
    ),
  ),
  FakeAppSeed(
    name="Стипендия ИТМО",
    developer="Студенческий ФинТех ИТМО",
    category_slug="finance",
    age_rating=12,
    package_name="ru.itmo.stipend",
    description_short="Учёт стипендий, проектных грантов и студенческих скидок в Санкт-Петербурге.",
    description_full=(
      "Держите университетский бюджет под контролем с первого курса до выпуска.\n\n"
      "Ключевые возможности:\n"
      "- Прогноз ежемесячных выплат академической и повышенной стипендии ПГАС.\n"
      "- Учёт призовых грантов с хакатонов и напоминания о сроках оплаты обучения.\n"
      "- Подборка проверенных студенческих скидок в кафе, книжных магазинах и музеях рядом с вузом."
    ),
    accent_rgb=(21, 128, 61),
    secondary_rgb=(52, 211, 153),
    builds=(
      BuildSeed("2.2.0", 220, "arm64-v8a", 24_700_000),
      BuildSeed("2.1.3", 213, "arm64-v8a", 23_980_000),
    ),
  ),
  FakeAppSeed(
    name="Вязьма Сплит",
    developer="Сообщество разработчиков Вяземского",
    category_slug="finance",
    age_rating=12,
    package_name="ru.itmo.dormsplit",
    description_short="Совместный учёт покупок, доставки воды и расходов с соседями по общежитию.",
    description_full=(
      "Создано жителями общежитий ИТМО, чтобы делить общие расходы честно и без путаницы.\n\n"
      "Ключевые возможности:\n"
      "- Сканирование чеков из супермаркетов и быстрое распределение позиций между соседями.\n"
      "- Автоматическое упрощение взаиморасчётов с минимальным числом переводов в месяц.\n"
      "- Общий график дежурств и очередность заказа бутилированной воды."
    ),
    accent_rgb=(5, 150, 105),
    secondary_rgb=(163, 230, 53),
    builds=(
      BuildSeed("1.4.1", 141, "arm64-v8a", 15_430_000),
      BuildSeed("1.4.1", 141, "universal", 19_800_000),
      BuildSeed("1.3.0", 130, "arm64-v8a", 14_900_000),
    ),
  ),
  FakeAppSeed(
    name="Навигатор по кампусам ИТМО",
    developer="ГеоЛаборатория ИТМО",
    category_slug="transport",
    age_rating=0,
    package_name="ru.itmo.navigator",
    description_short="Поэтажные карты и пошаговые маршруты до нужной аудитории во всех корпусах ИТМО.",
    description_full=(
      "Больше не придётся искать нужный кабинет в лабиринте коридоров в первую неделю семестра.\n\n"
      "Ключевые возможности:\n"
      "- Подробные поэтажные планы корпусов на Кронверкском 49, Ломоносова 9 и Биржевой линии 14.\n"
      "- Быстрый поиск по номеру аудитории с учётом лифтов и маршрутов без ступенек.\n"
      "- Пешие переходы между корпусами, коворкингами и ближайшими выходами из метро."
    ),
    accent_rgb=(37, 99, 235),
    secondary_rgb=(96, 165, 250),
    builds=(
      BuildSeed("3.0.0", 300, "arm64-v8a", 46_820_000),
      BuildSeed("3.0.0", 300, "armeabi-v7a", 42_500_000),
      BuildSeed("2.9.1", 291, "arm64-v8a", 45_100_000),
    ),
  ),
  FakeAppSeed(
    name="Невский Транзит ИТМО",
    developer="Кампусная мобильность ИТМО",
    category_slug="transport",
    age_rating=0,
    package_name="ru.itmo.commute",
    description_short="Маршруты к началу пар с учётом метро, пересадок и графика развода мостов.",
    description_full=(
      "Стройте надёжные маршруты между общежитиями, корпусами ИТМО и центром Санкт-Петербурга.\n\n"
      "Ключевые возможности:\n"
      "- Уведомления о времени выхода, синхронизированные с вашей первой утренней парой.\n"
      "- Подсказки быстрых пересадок на станциях «Горьковская», «Спортивная» и «Владимирская».\n"
      "- Сезонное расписание развода мостов через Неву для возвращения с ночных хакатонов."
    ),
    accent_rgb=(14, 116, 144),
    secondary_rgb=(125, 211, 252),
    builds=(
      BuildSeed("1.9.4", 194, "arm64-v8a", 26_150_000),
      BuildSeed("1.8.9", 189, "arm64-v8a", 25_600_000),
    ),
  ),
  FakeAppSeed(
    name="Барс Раннер: Выживание в сессию",
    developer="Кронбарс Интерактив",
    category_slug="games",
    age_rating=6,
    package_name="ru.itmo.games.barsrunner",
    description_short="Аркадный раннер по коридорам университета: собери 60 баллов БАРС до дедлайна.",
    description_full=(
      "Играйте за энергичного снежного барса ИТМО и успейте закрыть сессию до полуночи!\n\n"
      "Ключевые возможности:\n"
      "- Уворачивайтесь от летящих баг-репортов, подбирайте кофе и бонусные баллы за лабораторные.\n"
      "- Открывайте пиксельные локации Кронверкского дворика и общежития на Вяземском.\n"
      "- Еженедельная университетская таблица рекордов и полноценная игра без интернета."
    ),
    accent_rgb=(192, 38, 211),
    secondary_rgb=(250, 204, 21),
    builds=(
      BuildSeed("1.7.0", 170, "arm64-v8a", 64_320_000),
      BuildSeed("1.7.0", 170, "armeabi-v7a", 58_900_000),
      BuildSeed("1.6.2", 162, "arm64-v8a", 62_100_000),
    ),
  ),
  FakeAppSeed(
    name="Оборона Кронверка",
    developer="Клуб разработки игр ИТМО",
    category_slug="games",
    age_rating=12,
    package_name="ru.itmo.games.kronverktd",
    description_short="Тактическая защита башнями на Петроградской стороне с лазерными турелями фотоники.",
    description_full=(
      "Защитите цифровой кампус от волн сбойных ботов и синтаксических гремлинов.\n\n"
      "Ключевые возможности:\n"
      "- Улучшайте квантовые фотонные лазеры, поля замедления на нейросетях и автономных дронов.\n"
      "- 24 проработанные карты по мотивам мостов Петербурга и университетских двориков.\n"
      "- Редактор собственных волн, чтобы бросить вызов одногруппникам."
    ),
    accent_rgb=(79, 70, 229),
    secondary_rgb=(244, 63, 94),
    builds=(
      BuildSeed("1.2.0", 120, "arm64-v8a", 82_400_000),
      BuildSeed("1.1.0", 110, "arm64-v8a", 79_850_000),
    ),
  ),
  FakeAppSeed(
    name="ИТМО Справки и Пропуск",
    developer="Административные сервисы ИТМО",
    category_slug="government",
    age_rating=12,
    package_name="ru.itmo.studentpass",
    description_short="Заказ справок об обучении, статус электронного пропуска и запись в деканат.",
    description_full=(
      "Решайте университетские формальности онлайн без очередей в коридорах.\n\n"
      "Ключевые возможности:\n"
      "- Заказ официальных справок о статусе студента и выписок из зачётной книжки.\n"
      "- Проверка статуса кампусного пропуска и быстрая заявка на перевыпуск.\n"
      "- Пошаговые напоминания о сроках регистрации и продлении документов для иностранных студентов."
    ),
    accent_rgb=(30, 58, 138),
    secondary_rgb=(147, 197, 253),
    builds=(
      BuildSeed("2.5.0", 250, "arm64-v8a", 21_480_000),
      BuildSeed("2.4.2", 242, "arm64-v8a", 20_920_000),
    ),
  ),
  FakeAppSeed(
    name="Сервисы студента СПб",
    developer="Студенческий совет ИТМО",
    category_slug="government",
    age_rating=12,
    package_name="ru.itmo.spbservices",
    description_short="Гиды по БСК «Подорожник», прикреплению к поликлинике и городским стипендиям.",
    description_full=(
      "Всё, что нужно студенту в Санкт-Петербурге для оформления городских сервисов.\n\n"
      "Ключевые возможности:\n"
      "- Понятные чек-листы по оформлению студенческого «Подорожника» и читательских билетов.\n"
      "- Интерактивная карта студенческих поликлиник, отделений МФЦ и центров поддержки.\n"
      "- Календарь дедлайнов городских олимпиад, конкурсов и муниципальных грантов."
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
    f"Заглушка APK для ITMO.Market (не является установочным пакетом)\n"
    f"package={package_name}\n"
    f"version={version_name}\n"
    f"arch={architecture}\n"
  ).encode()


def _sorted_screenshots(directory: Path) -> list[Path]:
  if not directory.is_dir():
    return []
  return sorted(
    (p for p in directory.glob("*.png") if p.stem.isdigit()),
    key=lambda p: int(p.stem),
  )


def _sha256_bytes(data: bytes) -> str:
  return hashlib.sha256(data).hexdigest()


def seed_database() -> dict[str, UUID]:
  init_db()
  APPS_DIR.mkdir(parents=True, exist_ok=True)

  seeded_app_ids: dict[str, UUID] = {}

  with SessionLocal() as db:
    # Clear existing apps (cascades builds & FTS5 via triggers) and asset dirs; keep admins intact.
    for existing_app in db.scalars(select(App)).all():
      db.delete(existing_app)
    db.flush()

    shutil.rmtree(APPS_DIR, ignore_errors=True)
    APPS_DIR.mkdir(parents=True, exist_ok=True)

    valid_slugs = {slug for slug, _ in CATEGORIES}
    for existing_cat in db.scalars(select(Category)).all():
      if existing_cat.slug not in valid_slugs:
        db.delete(existing_cat)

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

    # Seed fake apps (staggered earlier dates so real apps appear first).
    base_time = datetime(2026, 12, 2, 9, 0, tzinfo=UTC)
    for index, fake_seed in enumerate(FAKE_APPS):
      category = category_by_slug[fake_seed.category_slug]
      created_at = base_time + timedelta(days=index)

      app_row = App(
        name=fake_seed.name,
        developer=fake_seed.developer,
        description_short=fake_seed.description_short,
        description_full=fake_seed.description_full,
        age_rating=fake_seed.age_rating,
        package_name=fake_seed.package_name,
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
        generate_icon_png(fake_seed.accent_rgb, fake_seed.secondary_rgb, variant=index + 1)
      )

      for shot_idx in range(3):
        (screenshots_dir / f"{shot_idx}.png").write_bytes(
          generate_screenshot_png(
            fake_seed.accent_rgb, fake_seed.secondary_rgb, screen_index=shot_idx
          )
        )

      for build_offset, build_seed in enumerate(fake_seed.builds):
        filename = f"{build_seed.version_name}-{build_seed.architecture}.apk"
        (apks_dir / filename).write_bytes(
          make_placeholder_apk(
            fake_seed.package_name, build_seed.version_name, build_seed.architecture
          )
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

      seeded_app_ids[fake_seed.package_name] = app_row.id

    # Replicate real apps with exact metadata, UUIDs, timestamps, builds, and assets.
    for real_seed in REAL_APPS:
      source_dir = ASSETS_DIR / real_seed.assets_subdir
      if not source_dir.is_dir():
        raise FileNotFoundError(f"Missing real app asset directory: {source_dir}")

      category = category_by_slug[real_seed.category_slug]

      app_row = App(
        id=real_seed.id,
        name=real_seed.name,
        developer=real_seed.developer,
        description_short=real_seed.description_short,
        description_full=real_seed.description_full,
        age_rating=real_seed.age_rating,
        package_name=real_seed.package_name,
        category_id=category.id,
        created_at=real_seed.created_at,
      )
      db.add(app_row)
      db.flush()

      app_dir = APPS_DIR / str(app_row.id)
      shutil.rmtree(app_dir, ignore_errors=True)
      app_dir.mkdir(parents=True, exist_ok=True)

      icon_src = source_dir / "icon.png"
      if icon_src.is_file():
        shutil.copy2(icon_src, app_dir / "icon.png")

      src_screenshots = _sorted_screenshots(source_dir / "screenshots")
      if src_screenshots:
        screenshots_dir = app_dir / "screenshots"
        screenshots_dir.mkdir(parents=True, exist_ok=True)
        for shot_src in src_screenshots:
          shutil.copy2(shot_src, screenshots_dir / shot_src.name)

      if real_seed.builds:
        apks_dir = app_dir / "apks"
        apks_dir.mkdir(parents=True, exist_ok=True)
        for build_seed in real_seed.builds:
          apk_src = source_dir / "apks" / build_seed.filename
          if not apk_src.is_file():
            raise FileNotFoundError(f"Missing real APK asset: {apk_src}")
          actual_size = apk_src.stat().st_size
          if actual_size != build_seed.size:
            raise ValueError(
              f"APK size mismatch for {apk_src}: expected {build_seed.size}, got {actual_size}"
            )
          shutil.copy2(apk_src, apks_dir / build_seed.filename)
          db.add(
            AppBuild(
              id=build_seed.id,
              app_id=app_row.id,
              version_name=build_seed.version_name,
              version_code=build_seed.version_code,
              architecture=build_seed.architecture,
              filename=build_seed.filename,
              size=build_seed.size,
              created_at=build_seed.created_at,
            )
          )

      seeded_app_ids[real_seed.package_name] = app_row.id

    db.commit()

    synced_embeddings = 0
    try:
      for app_row in db.scalars(select(App)).all():
        synced_embeddings += vector_search.sync_embedding(db, app_row)
      db.commit()
    except Exception:
      logger.exception("Failed to sync vector embeddings after seeding; continuing without them.")

  logger.info(
    "Seeded %d categories, %d real apps, %d fake ITMO apps, and %d embeddings.",
    len(CATEGORIES),
    len(REAL_APPS),
    len(FAKE_APPS),
    synced_embeddings,
  )
  return seeded_app_ids


def verify_seeded_database(seeded_app_ids: dict[str, UUID]) -> None:
  expected_app_count = len(REAL_APPS) + len(FAKE_APPS)
  expected_build_count = sum(len(seed.builds) for seed in REAL_APPS) + sum(
    len(seed.builds) for seed in FAKE_APPS
  )

  with SessionLocal() as db:
    cat_count = db.scalar(select(func.count(Category.id)))
    app_count = db.scalar(select(func.count(App.id)))
    build_count = db.scalar(select(func.count(AppBuild.id)))

    assert cat_count == len(CATEGORIES), f"Expected {len(CATEGORIES)} categories, got {cat_count}"
    assert app_count == expected_app_count, f"Expected {expected_app_count} apps, got {app_count}"
    assert build_count == expected_build_count, (
      f"Expected {expected_build_count} builds, got {build_count}"
    )

    category_ids_by_slug = {cat.slug: cat.id for cat in db.scalars(select(Category)).all()}
    for cat_id in category_ids_by_slug.values():
      assert cat_id.version == 4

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

    # Verify paginated listing returns every app without duplicates, newest first.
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
    assert seen_ids[:2] == [str(REAL_APPS[1].id), str(REAL_APPS[0].id)]

    # Verify category filtering across both real and fake apps.
    for slug, _ in CATEGORIES:
      expected_for_cat = sum(1 for seed in REAL_APPS if seed.category_slug == slug) + sum(
        1 for seed in FAKE_APPS if seed.category_slug == slug
      )
      cat_apps = client.get("/api/v1/apps/", params={"category": slug}).json()
      assert cat_apps["total"] == expected_for_cat

    # Verify FTS5 full-text search across real and fake Russian ITMO metadata.
    search_checks = {
      "зачётка": "ru.ifmo.itmostudents",
      "студофис": "ru.itmo.campus",
      "ICPC": "ru.itmo.icpc.arena",
      "фотонике": "ru.itmo.lectures",
      "Eduroam": "ru.itmo.nethelper",
      "Кронбарс": "ru.itmo.kronbars.fit",
      "общежитию": "ru.itmo.dormsplit",
      "Подорожник": "ru.itmo.spbservices",
      "стипендий": "ru.itmo.stipend",
    }
    for term, expected_pkg in search_checks.items():
      res = client.get("/api/v1/apps/", params={"search": term, "vector": "false"})
      assert res.status_code == 200
      packages = {item["package_name"] for item in res.json()["items"]}
      assert expected_pkg in packages, f"Expected {expected_pkg} when searching '{term}'"

    # Verify real apps match exact metadata, UUIDs, builds, icons, screenshots, and real APKs.
    for real_seed in REAL_APPS:
      source_dir = ASSETS_DIR / real_seed.assets_subdir

      detail = client.get(f"/api/v1/apps/{real_seed.id}")
      assert detail.status_code == 200
      assert detail.json() == {
        "id": str(real_seed.id),
        "name": real_seed.name,
        "developer": real_seed.developer,
        "description_short": real_seed.description_short,
        "description_full": real_seed.description_full,
        "age_rating": real_seed.age_rating,
        "category_id": str(category_ids_by_slug[real_seed.category_slug]),
        "package_name": real_seed.package_name,
      }

      icon = client.get(f"/api/v1/apps/{real_seed.id}/icon/")
      assert icon.status_code == 200
      assert icon.headers["content-type"] == "image/png"
      assert _sha256_bytes(icon.content) == _sha256_bytes((source_dir / "icon.png").read_bytes())

      expected_shots = _sorted_screenshots(source_dir / "screenshots")
      shots_resp = client.get(f"/api/v1/apps/{real_seed.id}/screenshots/")
      assert shots_resp.status_code == 200
      shots = shots_resp.json()
      assert len(shots) == len(expected_shots)
      for shot_url, expected_shot in zip(shots, expected_shots, strict=True):
        shot = client.get(f"/{shot_url}")
        assert shot.status_code == 200
        assert shot.headers["content-type"] == "image/png"
        assert _sha256_bytes(shot.content) == _sha256_bytes(expected_shot.read_bytes())

      builds_resp = client.get(f"/api/v1/builds/apps/{real_seed.id}")
      assert builds_resp.status_code == 200
      builds_data = builds_resp.json()
      assert builds_data["total"] == len(real_seed.builds)
      for build_seed, returned in zip(real_seed.builds, builds_data["items"], strict=True):
        assert returned["id"] == str(build_seed.id)
        assert returned["app_id"] == str(real_seed.id)
        assert returned["version_name"] == build_seed.version_name
        assert returned["version_code"] == build_seed.version_code
        assert returned["architecture"] == build_seed.architecture
        assert returned["filename"] == build_seed.filename
        assert returned["size"] == build_seed.size

        dl = client.get(f"/api/v1/builds/{build_seed.id}/download")
        assert dl.status_code == 200
        assert dl.headers["content-type"] == "application/vnd.android.package-archive"
        expected_apk = (source_dir / "apks" / build_seed.filename).read_bytes()
        assert _sha256_bytes(dl.content) == _sha256_bytes(expected_apk)

        arch_resp = client.get(
          f"/api/v1/builds/apps/{real_seed.id}",
          params={"architecture": build_seed.architecture, "only_latest": "true"},
        )
        assert arch_resp.status_code == 200
        assert [item["id"] for item in arch_resp.json()["items"]] == [str(build_seed.id)]

    # Verify detail, icon, screenshots, and builds endpoints for every fake app.
    for fake_seed in FAKE_APPS:
      app_id = seeded_app_ids[fake_seed.package_name]

      detail = client.get(f"/api/v1/apps/{app_id}")
      assert detail.status_code == 200
      assert detail.json()["name"] == fake_seed.name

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
      assert builds["total"] == len(fake_seed.builds)

      latest_resp = client.get(f"/api/v1/builds/apps/{app_id}", params={"only_latest": "true"})
      assert latest_resp.status_code == 200
      expected_arches = {b.architecture for b in fake_seed.builds}
      assert latest_resp.json()["total"] == len(expected_arches)

      first_build_id = builds["items"][0]["id"]
      dl = client.get(f"/api/v1/builds/{first_build_id}/download")
      assert dl.status_code == 200
      assert dl.headers["content-type"] == "application/vnd.android.package-archive"
      assert fake_seed.package_name.encode() in dl.content

  logger.info(
    "Verification passed: %d categories, %d real apps, %d fake apps, %d builds, icons, screenshots, APKs, and FTS5 OK.",
    len(CATEGORIES),
    len(REAL_APPS),
    len(FAKE_APPS),
    expected_build_count,
  )


def main() -> None:
  seeded_app_ids = seed_database()
  verify_seeded_database(seeded_app_ids)


if __name__ == "__main__":
  main()
