import 'package:app/flutter.dart';
import 'package:app/prototype/poc/poc_models.dart';

// Sorted alphabetically by name, matching CategoryRepository / server ordering.
const pocCategories = <PrototypeCategory>[
  PrototypeCategory(
    id: "cat-finance",
    name: "Finance",
    slug: "finance",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-games",
    name: "Games",
    slug: "games",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-government",
    name: "Government",
    slug: "government",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-tools",
    name: "Tools",
    slug: "tools",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-transport",
    name: "Transport",
    slug: "transport",
    appsCount: 2,
  ),
];

const pocApps = <PrototypeAppItem>[
  PrototypeAppItem(
    id: "app-payflow",
    name: "PayFlow",
    developer: "PayFlow LLC",
    categoryId: "cat-finance",
    packageName: "ru.payflow.app",
    shortDescription: "Instant transfers, cards, and spending insights.",
    fullDescription:
        "Manage everyday payments, virtual cards, and monthly budgets in one "
        "place. Track expenses by category, split bills with friends, and "
        "receive real-time notifications for every transaction.",
    ageRating: 6,
    screenshotCount: 4,
    color: Color(0xFF0F766E),
    icon: MaterialSymbols.credit_card_rounded,
  ),
  PrototypeAppItem(
    id: "app-coinvault",
    name: "CoinVault",
    developer: "Nordic FinTech",
    categoryId: "cat-finance",
    packageName: "com.nordicfintech.coinvault",
    shortDescription: "Savings goals and currency converter.",
    fullDescription:
        "Set automatic savings targets, monitor exchange rates, and plan "
        "recurring payments with a clean, distraction-free interface.",
    ageRating: 12,
    screenshotCount: 3,
    color: Color(0xFFB45309),
    icon: MaterialSymbols.savings_rounded,
  ),
  PrototypeAppItem(
    id: "app-itmo-campus",
    name: "ITMO.Campus",
    developer: "ITMO University",
    categoryId: "cat-tools",
    packageName: "ru.itmo.campus",
    shortDescription: "Schedule, campus map, and digital student ID.",
    fullDescription:
        "Everything needed for campus life: up-to-date class timetables, "
        "building navigation, exam grades, and quick digital pass access.",
    ageRating: 0,
    screenshotCount: 4,
    color: Color(0xFF1D4ED8),
    icon: MaterialSymbols.school_rounded,
  ),
  PrototypeAppItem(
    id: "app-quickscan",
    name: "QuickScan",
    developer: "ToolBox Studio",
    categoryId: "cat-tools",
    packageName: "studio.toolbox.quickscan",
    shortDescription: "Fast QR, barcode, and document scanner.",
    fullDescription:
        "Scan QR codes, Wi-Fi credentials, and paper documents directly to "
        "PDF. Works completely offline with automatic edge detection.",
    ageRating: 0,
    screenshotCount: 3,
    color: Color(0xFF4338CA),
    icon: MaterialSymbols.qr_code_scanner_rounded,
  ),
  PrototypeAppItem(
    id: "app-pixel-quest",
    name: "Pixel Quest",
    developer: "PixelForge Games",
    categoryId: "cat-games",
    packageName: "games.pixelforge.quest",
    shortDescription: "Turn-based dungeon crawler with procedural floors.",
    fullDescription:
        "Explore randomly generated dungeons, collect relics, and master "
        "tactical turn-based combat across dozens of hand-crafted biomes.",
    ageRating: 12,
    screenshotCount: 5,
    color: Color(0xFF7E22CE),
    icon: MaterialSymbols.castle_rounded,
  ),
  PrototypeAppItem(
    id: "app-block-2048",
    name: "Block 2048",
    developer: "SimplePlay",
    categoryId: "cat-games",
    packageName: "com.simpleplay.block2048",
    shortDescription: "Minimalist number puzzle with daily boards.",
    fullDescription:
        "Slide matching tiles to reach 2048 and beyond. Includes undo support, "
        "daily leaderboards, and multiple grid sizes.",
    ageRating: 0,
    hasIcon: false,
    screenshotCount: 3,
    color: Color(0xFFC2410C),
    icon: MaterialSymbols.grid_view_rounded,
  ),
  PrototypeAppItem(
    id: "app-civichub",
    name: "CivicHub",
    developer: "Digital Services Agency",
    categoryId: "cat-government",
    packageName: "gov.digital.civichub",
    shortDescription: "Digital documents, appointments, and public forms.",
    fullDescription:
        "Book municipal appointments, store verified digital certificates, and "
        "track application statuses securely from your phone.",
    ageRating: 6,
    screenshotCount: 4,
    color: Color(0xFF0066CC),
    icon: MaterialSymbols.verified_user_rounded,
  ),
  PrototypeAppItem(
    id: "app-taxbuddy",
    name: "TaxBuddy",
    developer: "Public Finance Lab",
    categoryId: "cat-government",
    packageName: "ru.publicfinancelab.taxbuddy",
    shortDescription: "Simple receipts and self-employed tax reminders.",
    fullDescription:
        "Issue digital receipts in seconds, view annual income summaries, and "
        "get timely reminders before filing deadlines.",
    ageRating: 16,
    screenshotCount: 0,
    color: Color(0xFF0369A1),
    icon: MaterialSymbols.receipt_long_rounded,
  ),
  PrototypeAppItem(
    id: "app-cityroute",
    name: "CityRoute",
    developer: "MetroMaps Inc.",
    categoryId: "cat-transport",
    packageName: "com.metromaps.cityroute",
    shortDescription: "Live transit arrivals, offline maps, and routing.",
    fullDescription:
        "Plan bus, metro, and walking trips with real-time arrival estimates. "
        "Download city maps for reliable offline navigation anywhere.",
    ageRating: 0,
    screenshotCount: 4,
    color: Color(0xFF15803D),
    icon: MaterialSymbols.map_rounded,
  ),
  PrototypeAppItem(
    id: "app-railpass",
    name: "RailPass",
    developer: "Transit Tickets Corp.",
    categoryId: "cat-transport",
    packageName: "com.transittickets.railpass",
    shortDescription: "Train timetables, seat maps, and mobile tickets.",
    fullDescription:
        "Search suburban and intercity rail routes, pick seats on interactive "
        "car diagrams, and keep boarding passes ready offline.",
    ageRating: 8,
    screenshotCount: 3,
    color: Color(0xFFB91C1C),
    icon: MaterialSymbols.train_rounded,
  ),
];

final pocBuilds = <PrototypeAppBuild>[
  PrototypeAppBuild(
    id: "bld-payflow-arm64",
    appId: "app-payflow",
    versionName: "4.2.0",
    versionCode: 420,
    architecture: "arm64-v8a",
    fileName: "payflow-4.2.0-arm64-v8a.apk",
    sizeInBytes: 49356800,
    createdAt: DateTime.utc(2026, 12, 12, 10, 30),
  ),
  PrototypeAppBuild(
    id: "bld-payflow-armv7",
    appId: "app-payflow",
    versionName: "4.2.0",
    versionCode: 420,
    architecture: "armeabi-v7a",
    fileName: "payflow-4.2.0-armeabi-v7a.apk",
    sizeInBytes: 44105728,
    createdAt: DateTime.utc(2026, 12, 12, 10, 30),
  ),
  PrototypeAppBuild(
    id: "bld-coinvault-universal",
    appId: "app-coinvault",
    versionName: "2.8.1",
    versionCode: 281,
    architecture: "universal",
    fileName: "coinvault-2.8.1-universal.apk",
    sizeInBytes: 32256000,
    createdAt: DateTime.utc(2026, 11, 28, 16, 15),
  ),
  PrototypeAppBuild(
    id: "bld-itmo-campus-arm64",
    appId: "app-itmo-campus",
    versionName: "3.5.0",
    versionCode: 350,
    architecture: "arm64-v8a",
    fileName: "itmo-campus-3.5.0-arm64-v8a.apk",
    sizeInBytes: 27033600,
    createdAt: DateTime.utc(2026, 12, 18, 9, 0),
  ),
  PrototypeAppBuild(
    id: "bld-itmo-campus-universal",
    appId: "app-itmo-campus",
    versionName: "3.5.0",
    versionCode: 350,
    architecture: "universal",
    fileName: "itmo-campus-3.5.0-universal.apk",
    sizeInBytes: 35127296,
    createdAt: DateTime.utc(2026, 12, 18, 9, 0),
  ),
  PrototypeAppBuild(
    id: "bld-quickscan-arm64",
    appId: "app-quickscan",
    versionName: "1.9.4",
    versionCode: 194,
    architecture: "arm64-v8a",
    fileName: "quickscan-1.9.4-arm64-v8a.apk",
    sizeInBytes: 15155200,
    createdAt: DateTime.utc(2026, 12, 5, 14, 20),
  ),
  PrototypeAppBuild(
    id: "bld-pixel-quest-arm64",
    appId: "app-pixel-quest",
    versionName: "1.4.2",
    versionCode: 142,
    architecture: "arm64-v8a",
    fileName: "pixel-quest-1.4.2-arm64-v8a.apk",
    sizeInBytes: 91443200,
    createdAt: DateTime.utc(2026, 12, 15, 19, 45),
  ),
  PrototypeAppBuild(
    id: "bld-pixel-quest-x86_64",
    appId: "app-pixel-quest",
    versionName: "1.4.2",
    versionCode: 142,
    architecture: "x86_64",
    fileName: "pixel-quest-1.4.2-x86_64.apk",
    sizeInBytes: 94896128,
    createdAt: DateTime.utc(2026, 12, 15, 19, 45),
  ),
  PrototypeAppBuild(
    id: "bld-block-2048-universal",
    appId: "app-block-2048",
    versionName: "2.1.0",
    versionCode: 210,
    architecture: "universal",
    fileName: "block-2048-2.1.0-universal.apk",
    sizeInBytes: 12390400,
    createdAt: DateTime.utc(2026, 10, 22, 11, 10),
  ),
  PrototypeAppBuild(
    id: "bld-civichub-arm64",
    appId: "app-civichub",
    versionName: "6.0.3",
    versionCode: 603,
    architecture: "arm64-v8a",
    fileName: "civichub-6.0.3-arm64-v8a.apk",
    sizeInBytes: 56012800,
    createdAt: DateTime.utc(2026, 12, 19, 8, 15),
  ),
  PrototypeAppBuild(
    id: "bld-civichub-armv7",
    appId: "app-civichub",
    versionName: "6.0.3",
    versionCode: 603,
    architecture: "armeabi-v7a",
    fileName: "civichub-6.0.3-armeabi-v7a.apk",
    sizeInBytes: 51904512,
    createdAt: DateTime.utc(2026, 12, 19, 8, 15),
  ),
  PrototypeAppBuild(
    id: "bld-taxbuddy-universal",
    appId: "app-taxbuddy",
    versionName: "2.3.0",
    versionCode: 230,
    architecture: "universal",
    fileName: "taxbuddy-2.3.0-universal.apk",
    sizeInBytes: 23449600,
    createdAt: DateTime.utc(2026, 11, 14, 13, 0),
  ),
  PrototypeAppBuild(
    id: "bld-cityroute-arm64",
    appId: "app-cityroute",
    versionName: "5.1.2",
    versionCode: 512,
    architecture: "arm64-v8a",
    fileName: "cityroute-5.1.2-arm64-v8a.apk",
    sizeInBytes: 64921600,
    createdAt: DateTime.utc(2026, 12, 16, 17, 5),
  ),
  PrototypeAppBuild(
    id: "bld-railpass-arm64",
    appId: "app-railpass",
    versionName: "3.0.7",
    versionCode: 307,
    architecture: "arm64-v8a",
    fileName: "railpass-3.0.7-arm64-v8a.apk",
    sizeInBytes: 38502400,
    createdAt: DateTime.utc(2026, 12, 2, 12, 40),
  ),
];

const preferredDeviceArchitectures = <String>["arm64-v8a", "armeabi-v7a"];

const _universalArchitectures = <String>{"universal", "noarch", "all"};

PrototypeCategory pocCategoryById(String id) => pocCategories.firstWhere(
  (category) => category.id == id,
  orElse: () => pocCategories.first,
);

PrototypeCategory pocCategoryBySlug(String slug) => pocCategories.firstWhere(
  (category) => category.slug == slug,
  orElse: () => pocCategories.first,
);

IconData categoryIconForSlug(String slug) => switch (slug) {
  "finance" => MaterialSymbols.account_balance_wallet_rounded,
  "games" => MaterialSymbols.sports_esports_rounded,
  "government" => MaterialSymbols.account_balance_rounded,
  "tools" => MaterialSymbols.build_rounded,
  "transport" => MaterialSymbols.directions_transit_rounded,
  _ => MaterialSymbols.category_rounded,
};

List<PrototypeAppBuild> latestBuildsForApp(String appId) =>
    pocBuilds.where((build) => build.appId == appId).toList();

PrototypeAppBuild? selectRecommendedBuild(List<PrototypeAppBuild> builds) {
  if (builds.isEmpty) return null;
  final byArch = <String, PrototypeAppBuild>{};
  for (final build in builds) {
    final key = build.architecture.toLowerCase();
    final existing = byArch[key];
    if (existing == null || build.versionCode > existing.versionCode) {
      byArch[key] = build;
    }
  }
  for (final arch in preferredDeviceArchitectures) {
    if (byArch[arch] case final match?) return match;
  }
  for (final universal in _universalArchitectures) {
    if (byArch[universal] case final match?) return match;
  }
  return null;
}

PrototypeAppBuild? recommendedBuildForApp(String appId) =>
    selectRecommendedBuild(latestBuildsForApp(appId));

// Strictly same-category apps only, matching AppDetailBloc._loadSimilarApps.
List<PrototypeAppItem> similarAppsFor(PrototypeAppItem current) => pocApps
    .where(
      (app) => app.id != current.id && app.categoryId == current.categoryId,
    )
    .take(5)
    .toList();

String formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }
  if (bytes >= 1024) {
    return "${(bytes / 1024).toStringAsFixed(0)} KB";
  }
  return "$bytes B";
}

String formatReleaseDate(DateTime date) {
  const months = <String>[
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];
  final utc = date.toUtc();
  return "${months[utc.month - 1]} ${utc.day}, ${utc.year}";
}
