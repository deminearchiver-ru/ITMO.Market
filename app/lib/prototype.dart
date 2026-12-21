import 'dart:async';
import 'dart:math' as math;

import 'package:app/flutter.dart';
import 'package:app/app.dart' show AppTheme;
import 'package:flutter/gestures.dart';
import 'package:motor/motor.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toast/toast.dart';

void main() => runApp(const PrototypeApp());

class PrototypeApp extends StatefulWidget {
  const new({super.key});

  @override
  State<PrototypeApp> createState() => _PrototypeAppState();
}

class _PrototypeAppState extends State<PrototypeApp> {
  final _installStore = _InstallStore();

  @override
  void dispose() {
    _installStore.dispose();
    super.dispose();
  }

  Widget _buildNavigatorWrapper(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return DefaultLocalizedTextStyle(
      style: typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
      child: TouchGroup(child: child),
    );
  }

  Widget _buildApp(BuildContext context) => _InstallStoreScope(
    notifier: _installStore,
    child: RawMaterialApp(
      // Debugging
      debugShowCheckedModeBanner: false,
      scrollBehavior: kDebugMode
          ? const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            )
          : null,

      // Localization
      title: "ITMO.Market",

      // Navigation
      builder: _buildNavigatorWrapper,
      home: const OnboardingScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final appBuilder = Builder(key: GlobalObjectKey(this), builder: _buildApp);
    return AppTheme(child: appBuilder);
  }
}

// ---------------------------------------------------------------------------
// Prototype data models (mirrors AppCategory, AppInfo, AppBuild) & static data
// ---------------------------------------------------------------------------

class const PrototypeCategory({
  required final String id,
  required final String name,
  required final String slug,
  required final int appsCount,
});

class const PrototypeAppBuild({
  required final String id,
  required final String appId,
  required final String versionName,
  required final int versionCode,
  required final String architecture,
  required final String fileName,
  required final int sizeInBytes,
  required final DateTime createdAt,
});

class const PrototypeAppItem({
  required final String id,
  required final String name,
  required final String developer,
  required final String categoryId,
  required final String packageName,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  final bool hasIcon = true,
  required final int screenshotCount,
  required final Color color,
  required final IconData icon,
}) {
  String get ageRatingLabel => "$ageRating+";
}

// Sorted alphabetically by name, matching CategoryRepository / server ordering.
const _categories = <PrototypeCategory>[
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

const _apps = <PrototypeAppItem>[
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

final _builds = <PrototypeAppBuild>[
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

const _preferredDeviceArchitectures = <String>["arm64-v8a", "armeabi-v7a"];
const _universalArchitectures = <String>{"universal", "noarch", "all"};

PrototypeCategory _categoryById(String id) => _categories.firstWhere(
  (category) => category.id == id,
  orElse: () => _categories.first,
);

PrototypeCategory _categoryBySlug(String slug) => _categories.firstWhere(
  (category) => category.slug == slug,
  orElse: () => _categories.first,
);

IconData _categoryIconForSlug(String slug) => switch (slug) {
  "finance" => MaterialSymbols.account_balance_wallet_rounded,
  "games" => MaterialSymbols.sports_esports_rounded,
  "government" => MaterialSymbols.account_balance_rounded,
  "tools" => MaterialSymbols.build_rounded,
  "transport" => MaterialSymbols.directions_transit_rounded,
  _ => MaterialSymbols.category_rounded,
};

List<PrototypeAppBuild> _latestBuildsForApp(String appId) =>
    _builds.where((build) => build.appId == appId).toList();

PrototypeAppBuild? _selectRecommendedBuild(List<PrototypeAppBuild> builds) {
  if (builds.isEmpty) return null;
  final byArch = <String, PrototypeAppBuild>{};
  for (final build in builds) {
    final key = build.architecture.toLowerCase();
    final existing = byArch[key];
    if (existing == null || build.versionCode > existing.versionCode) {
      byArch[key] = build;
    }
  }
  for (final arch in _preferredDeviceArchitectures) {
    if (byArch[arch] case final match?) return match;
  }
  for (final universal in _universalArchitectures) {
    if (byArch[universal] case final match?) return match;
  }
  return null;
}

PrototypeAppBuild? _recommendedBuildForApp(String appId) =>
    _selectRecommendedBuild(_latestBuildsForApp(appId));

// Strictly same-category apps only, matching AppDetailBloc._loadSimilarApps.
List<PrototypeAppItem> _similarAppsFor(PrototypeAppItem current) => _apps
    .where(
      (app) => app.id != current.id && app.categoryId == current.categoryId,
    )
    .take(5)
    .toList();

String _formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }
  if (bytes >= 1024) {
    return "${(bytes / 1024).toStringAsFixed(0)} KB";
  }
  return "$bytes B";
}

String _formatReleaseDate(DateTime date) {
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

// ---------------------------------------------------------------------------
// Shared in-memory Play-Store-style app install / update / uninstall store
// (single unified Install action: Pending -> Downloading -> Installing ->
// Installed, with serial FIFO queue, cancel, update, uninstall & error retry)
// ---------------------------------------------------------------------------

sealed class const _InstallStatus() {
  bool get isInProgress =>
      this is _InstallPending ||
      this is _InstallDownloading ||
      this is _InstallInstalling ||
      this is _InstallUninstalling;
}

final class const _InstallNotInstalled() extends _InstallStatus;

final class const _InstallPending({
  required final PrototypeAppBuild build,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

final class const _InstallDownloading({
  required final PrototypeAppBuild build,
  required final double progress,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

final class const _InstallInstalling({
  required final PrototypeAppBuild build,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

final class const _InstallInstalled({
  required final String versionName,
  required final int versionCode,
}) extends _InstallStatus;

final class const _InstallUninstalling({
  required final _InstallInstalled previousInstalled,
}) extends _InstallStatus;

final class const _InstallFailed({
  required final String message,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

typedef _QueuedInstall = ({
  PrototypeAppItem app,
  PrototypeAppBuild build,
  _InstallInstalled? previousInstalled,
});

class _InstallStore extends ChangeNotifier {
  new() {
    // Pre-seed realistic device state: one up-to-date installed app and one
    // installed app with a newer build available to update.
    _statuses["ru.itmo.campus"] = const _InstallInstalled(
      versionName: "3.5.0",
      versionCode: 350,
    );
    _statuses["com.metromaps.cityroute"] = const _InstallInstalled(
      versionName: "5.0.0",
      versionCode: 500,
    );
  }

  final Map<String, _InstallStatus> _statuses = {};
  final List<_QueuedInstall> _queue = [];
  String? _activePackage;
  Timer? _activeTimer;
  final Map<String, Timer> _uninstallTimers = {};

  _InstallStatus statusOf(String packageName) =>
      _statuses[packageName] ?? const _InstallNotInstalled();

  bool hasUpdateAvailable(
    PrototypeAppItem app, {
    PrototypeAppBuild? build,
  }) {
    final status = statusOf(app.packageName);
    if (status is! _InstallInstalled) return false;
    final targetBuild = build ?? _recommendedBuildForApp(app.id);
    return targetBuild != null && targetBuild.versionCode > status.versionCode;
  }

  /// Starts a unified Google Play-style install or update flow:
  /// Pending -> Downloading (0%..100%) -> Installing -> Installed.
  void install(PrototypeAppItem app, {PrototypeAppBuild? build}) {
    final packageName = app.packageName;
    final current = statusOf(packageName);
    if (current.isInProgress) return;

    final previousInstalled = _installedSnapshotOf(current);
    final targetBuild = build ?? _recommendedBuildForApp(app.id);

    if (targetBuild == null) {
      _statuses[packageName] = _InstallFailed(
        message: "No compatible build available for ${app.name}.",
        previousInstalled: previousInstalled,
      );
      notifyListeners();
      return;
    }

    _queue.removeWhere((item) => item.app.packageName == packageName);
    _statuses[packageName] = _InstallPending(
      build: targetBuild,
      previousInstalled: previousInstalled,
    );
    _queue.add((
      app: app,
      build: targetBuild,
      previousInstalled: previousInstalled,
    ));
    notifyListeners();

    if (_activePackage == null) {
      _processQueue();
    }
  }

  /// Cancels a pending or downloading install/update. Non-cancellable once
  /// OS installation has begun.
  void cancel(String packageName) {
    final current = statusOf(packageName);
    final _InstallInstalled? restore;
    switch (current) {
      case _InstallPending(:final previousInstalled):
        restore = previousInstalled;
      case _InstallDownloading(:final previousInstalled):
        restore = previousInstalled;
      default:
        return;
    }

    _queue.removeWhere((item) => item.app.packageName == packageName);
    final wasActive = _activePackage == packageName;
    if (wasActive) {
      _activeTimer?.cancel();
      _activeTimer = null;
      _activePackage = null;
    }

    _restoreOrClear(packageName, restore);
    notifyListeners();

    if (wasActive) {
      _processQueue();
    }
  }

  /// Uninstalls an installed app with an async uninstalling phase.
  void uninstall(String packageName) {
    final current = statusOf(packageName);
    final installed = _installedSnapshotOf(current);
    if (installed == null || current.isInProgress) return;

    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = _InstallUninstalling(
      previousInstalled: installed,
    );
    notifyListeners();

    _uninstallTimers[packageName] = Timer(const Duration(milliseconds: 600), () {
      _uninstallTimers.remove(packageName);
      _statuses.remove(packageName);
      notifyListeners();
    });
  }

  void dismissError(String packageName) {
    final current = statusOf(packageName);
    if (current is! _InstallFailed) return;
    _restoreOrClear(packageName, current.previousInstalled);
    notifyListeners();
  }

  void simulateUpdateAvailable(PrototypeAppItem app) {
    final packageName = app.packageName;
    _cancelIfActiveOrQueued(packageName);
    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = const _InstallInstalled(
      versionName: "1.0.0",
      versionCode: 1,
    );
    notifyListeners();
    _processQueue();
  }

  void simulateFailure(String packageName, String message) {
    final previousInstalled = _installedSnapshotOf(statusOf(packageName));
    _cancelIfActiveOrQueued(packageName);
    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = _InstallFailed(
      message: message,
      previousInstalled: previousInstalled,
    );
    notifyListeners();
    _processQueue();
  }

  void openApp(PrototypeAppItem app) {
    final installed = _installedSnapshotOf(statusOf(app.packageName));
    if (installed != null) {
      Toast.show("Opening ${app.name}...", cancelCurrent: true);
    } else {
      Toast.show("Unable to open ${app.name}.", cancelCurrent: true);
    }
  }

  void _processQueue() {
    if (_activePackage != null || _queue.isEmpty) return;

    final next = _queue.removeAt(0);
    final packageName = next.app.packageName;
    final targetBuild = next.build;
    final previousInstalled = next.previousInstalled;
    _activePackage = packageName;

    // Brief "Pending..." phase before bytes start streaming.
    _activeTimer = Timer(const Duration(milliseconds: 450), () {
      if (_activePackage != packageName) return;

      const totalSteps = 10;
      var step = 0;
      _statuses[packageName] = _InstallDownloading(
        build: targetBuild,
        progress: 0.0,
        previousInstalled: previousInstalled,
      );
      notifyListeners();

      void scheduleDownloadTick() {
        _activeTimer = Timer(const Duration(milliseconds: 220), () {
          if (_activePackage != packageName) return;
          step += 1;
          if (step < totalSteps) {
            _statuses[packageName] = _InstallDownloading(
              build: targetBuild,
              progress: step / totalSteps,
              previousInstalled: previousInstalled,
            );
            notifyListeners();
            scheduleDownloadTick();
          } else {
            // Seamlessly hand off to the OS package installer.
            _statuses[packageName] = _InstallInstalling(
              build: targetBuild,
              previousInstalled: previousInstalled,
            );
            notifyListeners();

            _activeTimer = Timer(const Duration(milliseconds: 900), () {
              if (_activePackage != packageName) return;
              _activeTimer = null;
              _activePackage = null;
              _statuses[packageName] = _InstallInstalled(
                versionName: targetBuild.versionName,
                versionCode: targetBuild.versionCode,
              );
              notifyListeners();
              _processQueue();
            });
          }
        });
      }

      scheduleDownloadTick();
    });
  }

  void _cancelIfActiveOrQueued(String packageName) {
    _queue.removeWhere((item) => item.app.packageName == packageName);
    if (_activePackage == packageName) {
      _activeTimer?.cancel();
      _activeTimer = null;
      _activePackage = null;
    }
  }

  void _restoreOrClear(String packageName, _InstallInstalled? installed) {
    if (installed != null) {
      _statuses[packageName] = installed;
    } else {
      _statuses.remove(packageName);
    }
  }

  static _InstallInstalled? _installedSnapshotOf(_InstallStatus status) =>
      switch (status) {
        final _InstallInstalled installed => installed,
        _InstallPending(:final previousInstalled) ||
        _InstallDownloading(:final previousInstalled) ||
        _InstallInstalling(:final previousInstalled) ||
        _InstallFailed(:final previousInstalled) => previousInstalled,
        _InstallUninstalling(:final previousInstalled) => previousInstalled,
        _InstallNotInstalled() => null,
      };

  @override
  void dispose() {
    _activeTimer?.cancel();
    _activeTimer = null;
    _activePackage = null;
    _queue.clear();
    for (final timer in _uninstallTimers.values) {
      timer.cancel();
    }
    _uninstallTimers.clear();
    super.dispose();
  }
}

class _InstallStoreScope extends InheritedNotifier<_InstallStore> {
  const new({required super.notifier, required super.child});

  static _InstallStore of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InstallStoreScope>()!
      .notifier!;
}

// ---------------------------------------------------------------------------
// Shared screen-state helpers + MenuAnchor + pagination footer
// ---------------------------------------------------------------------------

enum _ScreenState(final String label) {
  content("State: Content"),
  loading("State: Loading"),
  empty("State: Empty"),
  paginationError("State: Pagination error"),
  error("State: Error"),
}

class const _ScreenStateMenu({
  required final _ScreenState current,
  required final ValueChanged<_ScreenState> onChanged,
  final List<_ScreenState> states = const [.content, .loading, .error],
  final List<({String label, IconData icon, VoidCallback onPressed})>
      extraActions =
      const [],
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final totalCount = states.length + extraActions.length;

    return MenuAnchor(
      animated: true,
      style: LegacyThemeFactory.createMenuStyle(
        colorTheme: colorTheme,
        elevationTheme: elevationTheme,
        shapeTheme: shapeTheme,
      ),
      builder: (context, controller, child) => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: IconButton(
          style: LegacyThemeFactory.createIconButtonStyle(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            color: .standard,
            tapTargetSize: .shrinkWrap,
          ),
          tooltip: "Preview screen state",
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const MoreVertIcon(),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < states.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == totalCount - 1,
              isSelected: states[i] == current,
            ),
            onPressed: () => onChanged(states[i]),
            leadingIcon: states[i] == current
                ? const Icon(MaterialSymbols.check_rounded)
                : const SizedBox.square(dimension: 24.0),
            child: Text(states[i].label),
          ),
        for (var j = 0; j < extraActions.length; j++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: states.isEmpty && j == 0,
              isLast: states.length + j == totalCount - 1,
            ),
            onPressed: extraActions[j].onPressed,
            leadingIcon: Icon(extraActions[j].icon),
            child: Text(extraActions[j].label),
          ),
      ],
    );
  }
}

class const _PaginationFooter({
  required final bool isLoadingMore,
  required final bool hasError,
  required final bool hasMore,
  required final VoidCallback onLoadMore,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    if (isLoadingMore) {
      return Padding(
        padding: const .symmetric(vertical: 16.0),
        child: Flex.horizontal(
          mainAxisAlignment: .center,
          spacing: 12.0,
          children: [
            SizedBox.square(
              dimension: 20.0,
              child: CircularProgressIndicator(
                value: null,
                strokeWidth: 2.0,
                color: colorTheme.primary,
              ),
            ),
            Text(
              "Loading more apps...",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (hasError) {
      return Padding(
        padding: const .fromLTRB(8.0, 8.0, 8.0, 8.0),
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
          color: colorTheme.errorContainer,
          child: Padding(
            padding: const .symmetric(horizontal: 16.0, vertical: 12.0),
            child: Flex.horizontal(
              spacing: 12.0,
              children: [
                Icon(
                  MaterialSymbols.error_rounded,
                  size: 20.0,
                  opticalSize: 20.0,
                  color: colorTheme.onErrorContainer,
                ),
                Flexible.tight(
                  child: Text(
                    "Couldn't load more apps.",
                    style: typescaleTheme.bodyMedium.toTextStyle(
                      color: colorTheme.onErrorContainer,
                    ),
                  ),
                ),
                SizedTouchTarget(
                  minimumSize: const .square(48.0),
                  child: FilledButton(
                    style: LegacyThemeFactory.createButtonStyle(
                      colorTheme: colorTheme,
                      elevationTheme: elevationTheme,
                      shapeTheme: shapeTheme,
                      stateTheme: stateTheme,
                      typescaleTheme: typescaleTheme,
                      size: .extraSmall,
                      color: .filled,
                      containerColor: colorTheme.error,
                      contentColor: colorTheme.onError,
                      tapTargetSize: .shrinkWrap,
                    ),
                    onPressed: onLoadMore,
                    child: const Text("Retry"),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!hasMore) return const SizedBox.shrink();

    return Padding(
      padding: const .symmetric(vertical: 12.0),
      child: Align.center(
        child: SizedTouchTarget(
          minimumSize: const .square(48.0),
          child: FilledButton(
            style: LegacyThemeFactory.createButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              size: .small,
              color: .tonal,
              tapTargetSize: .shrinkWrap,
            ),
            onPressed: onLoadMore,
            child: const Text("Load more"),
          ),
        ),
      ),
    );
  }
}

class const _ErrorStateView({required final VoidCallback onRetry})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Align.center(
      child: Padding(
        padding: const .all(24.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          spacing: 12.0,
          children: [
            SizedBox.square(
              dimension: 64.0,
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
                color: colorTheme.errorContainer,
                child: Align.center(
                  child: Icon(
                    MaterialSymbols.error_rounded,
                    size: 32.0,
                    opticalSize: 32.0,
                    color: colorTheme.onErrorContainer,
                  ),
                ),
              ),
            ),
            Text(
              "Failed to load data",
              style: typescaleTheme.titleMedium.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            Text(
              "Something went wrong. Please try again.",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 4.0),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: LegacyThemeFactory.createButtonStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                  stateTheme: stateTheme,
                  typescaleTheme: typescaleTheme,
                  size: .small,
                  color: .tonal,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: onRetry,
                child: const Text("Retry"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable Sliver App Bar (wired to SliverHeader + pull-to-refresh bottom)
// ---------------------------------------------------------------------------

class const _PrototypeAppBar({
  required final Widget title,
  final Widget? leading,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<_PrototypeAppBar> createState() => _PrototypeAppBarState();
}

class _PrototypeAppBarState extends State<_PrototypeAppBar> {
  late EdgeInsets _padding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverHeader(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        return SizedBox(
          width: .infinity,
          height: extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .fromLTRB(
                _padding.left,
                _padding.top,
                _padding.right,
                0.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  SizedBox(
                    height: _height,
                    child: Flex.horizontal(
                      children: [
                        if (widget.leading case final leading?) ...[
                          const SizedBox(width: 8.0),
                          leading,
                          const SizedBox(width: 8.0),
                        ] else
                          const SizedBox(width: 24.0),
                        Flexible.tight(child: widget.title),
                        for (final action in widget.actions) ...[
                          const SizedBox(width: 8.0),
                          action,
                        ],
                        const SizedBox(width: 8.0),
                      ],
                    ),
                  ),
                  if (widget.bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: bottomHeight,
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static const _height = 64.0;
}

// ---------------------------------------------------------------------------
// Home App Bar Launch Animation (Motor 2.0 · single Ticker · zero rebuilds)
// ---------------------------------------------------------------------------

final class const _NormalizedAxisConverter({
  required final double start,
  required final double end,
  required final double min,
  required final double max,
}) extends MotionConverter<double> with ComparableMotionConverter<double> {
  this : assert(end > start), assert(min <= start), assert(max >= end);

  double get _span => end - start;

  @override
  List<MotionDimension> get dimensions => [
    MotionDimension.bounded((min - start) / _span, (max - start) / _span),
  ];

  @override
  List<double> normalize(double value) => [(value - start) / _span];

  @override
  double denormalize(List<double> values) => start + values[0] * _span;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _NormalizedAxisConverter &&
          other.start == start &&
          other.end == end &&
          other.min == min &&
          other.max == max;

  @override
  int get hashCode => Object.hash(start, end, min, max);
}

const _homeLogoText = "ITMO.Market";
const _homeLogoFontFamily = "Google Sans Flex";
const _homeLogoRond = 100.0;
const _homeLogoStartWght = 1.0;
const _homeLogoEndWght = 1000.0;
const _homeLogoStartWdth = 25.0;
const _homeLogoEndWdth = 100.0;
const _homeLogoMaxWdth = 151.0;

const _unitIntervalConverter = _NormalizedAxisConverter(
  start: 0.0,
  end: 1.0,
  min: 0.0,
  max: 1.0,
);

TextStyle _buildHomeLogoTextStyle({
  required TextGeometry geometry,
  Color? color,
  required double wght,
  required double wdth,
}) => TextStyle(
  inherit: false,
  fontFamily: _homeLogoFontFamily,
  fontSize: geometry.size,
  height: geometry.lineHeight / geometry.size,
  letterSpacing: geometry.tracking,
  color: color,
  fontVariations: [
    const FontVariation("ROND", _homeLogoRond),
    FontVariation("wght", wght),
    FontVariation("wdth", wdth),
    FontVariation("opsz", geometry.size),
  ],
);

class const _AnimatedHomeAppBar({
  final Object? restartTrigger,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<_AnimatedHomeAppBar> createState() => _AnimatedHomeAppBarState();
}

class _AnimatedHomeAppBarState extends State<_AnimatedHomeAppBar>
    with SingleTickerProviderStateMixin {
  static const _height = 64.0;
  static const _layoutRevealDelay = Duration(milliseconds: 420);
  static const _logoFontMotion = MaterialSpringMotion.expressiveSpatialSlow();

  static final _logoOpacityTrack = Track<double>(
    _unitIntervalConverter,
    initial: 0.0,
    debugLabel: "homeAppBar.logoOpacity",
  );
  static final _logoWghtTrack = Track<double>(
    const _NormalizedAxisConverter(
      start: _homeLogoStartWght,
      end: _homeLogoEndWght,
      min: _homeLogoStartWght,
      max: _homeLogoEndWght,
    ),
    initial: _homeLogoStartWght,
    debugLabel: "homeAppBar.logoWght",
  );
  static final _logoWdthTrack = Track<double>(
    const _NormalizedAxisConverter(
      start: _homeLogoStartWdth,
      end: _homeLogoEndWdth,
      min: _homeLogoStartWdth,
      max: _homeLogoMaxWdth,
    ),
    initial: _homeLogoStartWdth,
    debugLabel: "homeAppBar.logoWdth",
  );
  static final _layoutProgressTrack = Track<double>(
    .single,
    initial: 0.0,
    debugLabel: "homeAppBar.layoutProgress",
  );
  static final _actionsOpacityTrack = Track<double>(
    _unitIntervalConverter,
    initial: 0.0,
    debugLabel: "homeAppBar.actionsOpacity",
  );

  late final TrackController _controller;
  late EdgeInsets _padding;

  void _playLaunchAnimation() {
    unawaited(
      _controller.animate([
        _logoOpacityTrack([
          const .to(1.0, motion: MaterialSpringMotion.expressiveEffectsFast()),
        ]),
        _logoWghtTrack([const .to(_homeLogoEndWght, motion: _logoFontMotion)]),
        _logoWdthTrack([const .to(_homeLogoEndWdth, motion: _logoFontMotion)]),
        _layoutProgressTrack([
          const .to(
            1.0,
            motion: MaterialSpringMotion.expressiveSpatialDefault(),
          ),
        ], delay: _layoutRevealDelay),
        _actionsOpacityTrack([
          const .to(1.0, motion: MaterialSpringMotion.expressiveEffectsSlow()),
        ], delay: _layoutRevealDelay),
      ]),
    );
  }

  void _restartLaunchAnimation() {
    _controller.set([
      _logoOpacityTrack.value(0.0),
      _logoWghtTrack.value(_homeLogoStartWght),
      _logoWdthTrack.value(_homeLogoStartWdth),
      _layoutProgressTrack.value(0.0),
      _actionsOpacityTrack.value(0.0),
    ]);
    _playLaunchAnimation();
  }

  @override
  void initState() {
    super.initState();
    _controller = TrackController(
      vsync: this,
      velocityTracking: const .off(),
      debugLabel: "homeAppBar",
    );
    _playLaunchAnimation();
  }

  @override
  void didUpdateWidget(_AnimatedHomeAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.restartTrigger != oldWidget.restartTrigger) {
      _restartLaunchAnimation();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverHeader(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        final typescaleTheme = TypescaleTheme.of(context);
        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);
        final logoGeometry = typescaleTheme.titleLargeEmphasized;

        return SizedBox(
          width: .infinity,
          height: extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .fromLTRB(
                _padding.left,
                _padding.top,
                _padding.right,
                0.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  SizedBox(
                    height: _height,
                    child: _AnimatedHomeAppBarLayout(
                      layoutProgressAnimation: _controller.animationOf(
                        _layoutProgressTrack,
                      ),
                      logoGeometry: logoGeometry,
                      textDirection: textDirection,
                      textScaler: textScaler,
                      logo: FadeTransition(
                        opacity: _controller.animationOf(_logoOpacityTrack),
                        child: _VariableFontLogo(
                          geometry: logoGeometry,
                          color: colorTheme.primary,
                          wghtAnimation: _controller.animationOf(
                            _logoWghtTrack,
                          ),
                          wdthAnimation: _controller.animationOf(
                            _logoWdthTrack,
                          ),
                          textDirection: textDirection,
                          textScaler: textScaler,
                        ),
                      ),
                      actions: FadeTransition(
                        opacity: _controller.animationOf(_actionsOpacityTrack),
                        child: Flex.horizontal(
                          mainAxisSize: .min,
                          spacing: 8.0,
                          children: widget.actions,
                        ),
                      ),
                    ),
                  ),
                  if (widget.bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: bottomHeight,
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class const _VariableFontLogo({
  required final TextGeometry geometry,
  required final Color color,
  required final Animation<double> wghtAnimation,
  required final Animation<double> wdthAnimation,
  required final TextDirection textDirection,
  required final TextScaler textScaler,
}) extends LeafRenderObjectWidget {
  @override
  _RenderVariableFontLogo createRenderObject(BuildContext context) => .new(
    geometry: geometry,
    color: color,
    wghtAnimation: wghtAnimation,
    wdthAnimation: wdthAnimation,
    textDirection: textDirection,
    textScaler: textScaler,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderVariableFontLogo renderObject,
  ) {
    renderObject
      ..geometry = geometry
      ..color = color
      ..wghtAnimation = wghtAnimation
      ..wdthAnimation = wdthAnimation
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderVariableFontLogo({
  required var TextGeometry _geometry,
  required var Color _color,
  required var Animation<double> _wghtAnimation,
  required var Animation<double> _wdthAnimation,
  required var TextDirection _textDirection,
  required var TextScaler _textScaler,
}) extends RenderBox {
  final TextPainter _textPainter = TextPainter(
    textDirection: _textDirection,
    textScaler: _textScaler,
    maxLines: 1,
  );

  set geometry(TextGeometry value) {
    if (_geometry == value) return;
    _geometry = value;
    markNeedsLayout();
  }

  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsLayout();
  }

  set wghtAnimation(Animation<double> value) {
    if (_wghtAnimation == value) return;
    if (attached) {
      _wghtAnimation.removeListener(_onAxisChanged);
      value.addListener(_onAxisChanged);
    }
    _wghtAnimation = value;
    markNeedsLayout();
  }

  set wdthAnimation(Animation<double> value) {
    if (_wdthAnimation == value) return;
    if (attached) {
      _wdthAnimation.removeListener(_onAxisChanged);
      value.addListener(_onAxisChanged);
    }
    _wdthAnimation = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _textPainter.textDirection = value;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _textPainter.textScaler = value;
    markNeedsLayout();
  }

  void _onAxisChanged() => markNeedsLayout();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _wghtAnimation.addListener(_onAxisChanged);
    _wdthAnimation.addListener(_onAxisChanged);
  }

  @override
  void detach() {
    _wghtAnimation.removeListener(_onAxisChanged);
    _wdthAnimation.removeListener(_onAxisChanged);
    super.detach();
  }

  TextSpan _buildSpan() => TextSpan(
    text: _homeLogoText,
    style: _buildHomeLogoTextStyle(
      geometry: _geometry,
      color: _color,
      wght: _wghtAnimation.value,
      wdth: _wdthAnimation.value,
    ),
  );

  @override
  void performLayout() {
    _textPainter
      ..text = _buildSpan()
      ..layout();
    size = constraints.constrain(_textPainter.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _textPainter.paint(context.canvas, offset);
  }

  @override
  void dispose() {
    _textPainter.dispose();
    super.dispose();
  }
}

enum _HomeAppBarSlot { logo, actions }

class const _AnimatedHomeAppBarLayout({
  required final Animation<double> layoutProgressAnimation,
  required final TextGeometry logoGeometry,
  required final TextDirection textDirection,
  required final TextScaler textScaler,
  required final Widget logo,
  required final Widget actions,
}) extends SlottedMultiChildRenderObjectWidget<_HomeAppBarSlot, RenderBox> {
  @override
  Iterable<_HomeAppBarSlot> get slots => _HomeAppBarSlot.values;

  @override
  Widget? childForSlot(_HomeAppBarSlot slot) => switch (slot) {
    .logo => logo,
    .actions => actions,
  };

  @override
  _RenderAnimatedHomeAppBarLayout createRenderObject(BuildContext context) =>
      .new(
        layoutProgressAnimation: layoutProgressAnimation,
        logoGeometry: logoGeometry,
        textDirection: textDirection,
        textScaler: textScaler,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAnimatedHomeAppBarLayout renderObject,
  ) {
    renderObject
      ..layoutProgressAnimation = layoutProgressAnimation
      ..logoGeometry = logoGeometry
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderAnimatedHomeAppBarLayout({
  required var Animation<double> _layoutProgressAnimation,
  required var TextGeometry _logoGeometry,
  required var TextDirection _textDirection,
  required var TextScaler _textScaler,
}) extends RenderBox
    with SlottedContainerRenderObjectMixin<_HomeAppBarSlot, RenderBox> {
  static const _barHeight = 64.0;
  static const _finalLogoStartInset = 24.0;
  static const _actionsEndInset = 8.0;

  final _clipRectLayer = LayerHandle<ClipRectLayer>();
  double? _cachedFinishedLogoWidth;

  RenderBox? get _logo => childForSlot(.logo);
  RenderBox? get _actions => childForSlot(.actions);

  set layoutProgressAnimation(Animation<double> value) {
    if (_layoutProgressAnimation == value) return;
    if (attached) {
      _layoutProgressAnimation.removeListener(_onProgressChanged);
      value.addListener(_onProgressChanged);
    }
    _layoutProgressAnimation = value;
    markNeedsLayout();
  }

  set logoGeometry(TextGeometry value) {
    if (_logoGeometry == value) return;
    _logoGeometry = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  void _onProgressChanged() => markNeedsLayout();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _layoutProgressAnimation.addListener(_onProgressChanged);
  }

  @override
  void detach() {
    _layoutProgressAnimation.removeListener(_onProgressChanged);
    super.detach();
  }

  double _measureFinishedLogoWidth() {
    if (_cachedFinishedLogoWidth case final cached?) return cached;
    final painter = TextPainter(
      textDirection: _textDirection,
      textScaler: _textScaler,
      maxLines: 1,
      text: TextSpan(
        text: _homeLogoText,
        style: _buildHomeLogoTextStyle(
          geometry: _logoGeometry,
          wght: _homeLogoEndWght,
          wdth: _homeLogoEndWdth,
        ),
      ),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return _cachedFinishedLogoWidth = width;
  }

  @override
  void performLayout() {
    final barWidth = constraints.hasBoundedWidth ? constraints.maxWidth : 412.0;
    final barHeight = constraints.constrainHeight(_barHeight);
    size = Size(barWidth, barHeight);

    final loose = BoxConstraints(maxWidth: barWidth, maxHeight: barHeight);
    final logo = _logo;
    final actions = _actions;
    logo?.layout(loose, parentUsesSize: true);
    actions?.layout(loose, parentUsesSize: true);

    final finalLogoWidth = _measureFinishedLogoWidth();
    final coupledDeltaX = math.max(
      0.0,
      (barWidth - finalLogoWidth) / 2.0 - _finalLogoStartInset,
    );
    final sharedShift = coupledDeltaX * (1.0 - _layoutProgressAnimation.value);
    final isRtl = _textDirection == .rtl;

    if (logo != null) {
      final finalLogoCenterX = isRtl
          ? barWidth - _finalLogoStartInset - finalLogoWidth / 2.0
          : _finalLogoStartInset + finalLogoWidth / 2.0;
      final movingCenterX = isRtl
          ? finalLogoCenterX - sharedShift
          : finalLogoCenterX + sharedShift;
      final logoX = movingCenterX - logo.size.width / 2.0;
      final logoY = (barHeight - logo.size.height) / 2.0;
      (logo.parentData! as BoxParentData).offset = Offset(logoX, logoY);
    }

    if (actions != null) {
      final actionsX = isRtl
          ? _actionsEndInset - sharedShift
          : barWidth - _actionsEndInset - actions.size.width + sharedShift;
      final actionsY = (barHeight - actions.size.height) / 2.0;
      (actions.parentData! as BoxParentData).offset = Offset(
        actionsX,
        actionsY,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintSlot(PaintingContext context, Offset offset) {
      for (final child in children) {
        final parentData = child.parentData! as BoxParentData;
        context.paintChild(child, parentData.offset + offset);
      }
    }

    _clipRectLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      paintSlot,
      oldLayer: _clipRectLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipRectLayer.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hitTestChild(RenderBox? child) {
      if (child == null) return false;
      final parentData = child.parentData! as BoxParentData;
      return result.addWithPaintOffset(
        offset: parentData.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
    }

    return hitTestChild(_actions) || hitTestChild(_logo);
  }
}

class const _SearchButton({required final VoidCallback onPressed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: LegacyThemeFactory.createButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          typescaleTheme: typescaleTheme,
          color: .filled,
          containerColor: colorTheme.surfaceContainerHighest,
          contentColor: colorTheme.onSurfaceVariant,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: onPressed,
        child: const Flex.horizontal(
          mainAxisSize: .min,
          spacing: 8.0,
          children: [SearchSparkIcon(opticalSize: 20.0), Text("Search")],
        ),
      ),
    );
  }
}

class const _BackIconButton({required final VoidCallback onPressed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: IconButton(
        style: LegacyThemeFactory.createIconButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          color: .standard,
          tapTargetSize: .shrinkWrap,
        ),
        tooltip: "Back",
        onPressed: onPressed,
        icon: const Icon(MaterialSymbols.arrow_back_rounded),
      ),
    );
  }
}

PreferredSizeWidget _buildPullToRefreshBottom(
  BuildContext context,
  DefaultPullToRefreshController controller,
) => buildBottomPullToRefresh(
  context: context,
  states: controller,
  child: Align.center(
    child: PullToRefreshFadeTransition(
      states: controller,
      endFraction: 0.4,
      dismissedScale: 0.4,
      child: PullToRefreshLoadingIndicator(states: controller),
    ),
  ),
);

// ---------------------------------------------------------------------------
// 1. Onboarding Screen (includes ServerHealthCubit / GET /api/v1/health check)
// ---------------------------------------------------------------------------

enum _ServerHealthStatus(final String label) {
  checking("Health: Checking"),
  healthy("Health: Healthy"),
  unhealthy("Health: Unhealthy"),
}

class OnboardingScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  _ServerHealthStatus _healthStatus = .checking;
  Timer? _healthTimer;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  @override
  void dispose() {
    _healthTimer?.cancel();
    super.dispose();
  }

  void _checkHealth() {
    _healthTimer?.cancel();
    setState(() => _healthStatus = .checking);
    _healthTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _healthStatus = .healthy);
      }
    });
  }

  void _setPreviewHealth(_ServerHealthStatus status) {
    _healthTimer?.cancel();
    setState(() => _healthStatus = status);
  }

  void _openStore(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    final (
      statusColor,
      statusContentColor,
      statusText,
    ) = switch (_healthStatus) {
      .checking => (
        colorTheme.surfaceContainerHigh,
        colorTheme.onSurfaceVariant,
        "Checking server status...",
      ),
      .healthy => (
        colorTheme.secondaryContainer,
        colorTheme.onSecondaryContainer,
        "Server online",
      ),
      .unhealthy => (
        colorTheme.errorContainer,
        colorTheme.onErrorContainer,
        "Server unavailable",
      ),
    };

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(
          padding.left + 24.0,
          padding.top + 8.0,
          padding.right + 24.0,
          padding.bottom + 24.0,
        ),
        child: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            Align.centerEnd(
              child: MenuAnchor(
                animated: true,
                style: LegacyThemeFactory.createMenuStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                ),
                builder: (context, controller, child) => SizedTouchTarget(
                  minimumSize: const .square(48.0),
                  child: IconButton(
                    style: LegacyThemeFactory.createIconButtonStyle(
                      colorTheme: colorTheme,
                      elevationTheme: elevationTheme,
                      shapeTheme: shapeTheme,
                      stateTheme: stateTheme,
                      color: .standard,
                      tapTargetSize: .shrinkWrap,
                    ),
                    tooltip: "Preview server health",
                    onPressed: () {
                      if (controller.isOpen) {
                        controller.close();
                      } else {
                        controller.open();
                      }
                    },
                    icon: const MoreVertIcon(),
                  ),
                ),
                menuChildren: [
                  for (var i = 0; i < _ServerHealthStatus.values.length; i++)
                    MenuItemButton(
                      style: LegacyThemeFactory.createMenuButtonStyle(
                        colorTheme: colorTheme,
                        elevationTheme: elevationTheme,
                        shapeTheme: shapeTheme,
                        stateTheme: stateTheme,
                        typescaleTheme: typescaleTheme,
                        isFirst: i == 0,
                        isLast: i == _ServerHealthStatus.values.length - 1,
                        isSelected:
                            _ServerHealthStatus.values[i] == _healthStatus,
                      ),
                      onPressed: () =>
                          _setPreviewHealth(_ServerHealthStatus.values[i]),
                      leadingIcon:
                          _ServerHealthStatus.values[i] == _healthStatus
                          ? const Icon(MaterialSymbols.check_rounded)
                          : const SizedBox.square(dimension: 24.0),
                      child: Text(_ServerHealthStatus.values[i].label),
                    ),
                ],
              ),
            ),
            const Flexible.tight(child: SizedBox.shrink()),
            Align.center(
              child: SizedBox.square(
                dimension: 96.0,
                child: Surface(
                  clipBehavior: .antiAlias,
                  shape: shapeTheme.applyCorner(
                    corner: shapeTheme.cornerExtraLarge,
                  ),
                  color: colorTheme.primaryContainer,
                  child: Align.center(
                    child: Icon(
                      MaterialSymbols.storefront_rounded,
                      size: 48.0,
                      opticalSize: 48.0,
                      color: colorTheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              "Welcome to ITMO.Market",
              style: typescaleTheme.headlineMediumEmphasized.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 12.0),
            Text(
              "Discover, download, and manage Android apps across Finance, "
              "Games, Government, Tools, and Transport.",
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 20.0),
            Align.center(
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
                color: statusColor,
                child: Padding(
                  padding: const .symmetric(horizontal: 14.0, vertical: 8.0),
                  child: Flex.horizontal(
                    mainAxisSize: .min,
                    spacing: 8.0,
                    children: [
                      switch (_healthStatus) {
                        .checking => SizedBox.square(
                          dimension: 16.0,
                          child: CircularProgressIndicator(
                            value: null,
                            strokeWidth: 2.0,
                            color: statusContentColor,
                          ),
                        ),
                        .healthy => Icon(
                          MaterialSymbols.check_circle_rounded,
                          fill: 1.0,
                          size: 18.0,
                          opticalSize: 20.0,
                          color: statusContentColor,
                        ),
                        .unhealthy => Icon(
                          MaterialSymbols.cloud_off_rounded,
                          size: 18.0,
                          opticalSize: 20.0,
                          color: statusContentColor,
                        ),
                      },
                      Text(
                        statusText,
                        style: typescaleTheme.labelLarge.toTextStyle(
                          color: statusContentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Flexible.tight(child: SizedBox.shrink()),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: switch (_healthStatus) {
                .unhealthy => FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .medium,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: _checkHealth,
                  child: const Text("Retry Connection"),
                ),
                .checking || .healthy => FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .medium,
                    color: .filled,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: _healthStatus == .healthy
                      ? () => _openStore(context)
                      : null,
                  child: const Text("Explore Apps"),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. App Showcase Screen (all apps or filtered by category, with pagination)
// ---------------------------------------------------------------------------

class StoreScreen extends StatefulWidget {
  const new({super.key, this.category});

  final PrototypeCategory? category;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  static const _pageSize = 6;

  _ScreenState _screenState = .content;
  String? _selectedCategorySlug;
  int _appBarRestartCount = 0;
  int _loadedCount = _pageSize;
  bool _isLoadingMore = false;
  Timer? _paginationTimer;

  @override
  void dispose() {
    _paginationTimer?.cancel();
    super.dispose();
  }

  PrototypeCategory? get _activeCategory =>
      widget.category ??
      switch (_selectedCategorySlug) {
        final slug? => _categoryBySlug(slug),
        null => null,
      };

  List<PrototypeAppItem> get _allMatchingApps => switch (_activeCategory) {
    final category? =>
      _apps.where((app) => app.categoryId == category.id).toList(),
    null => _apps,
  };

  List<PrototypeAppItem> get _pagedApps {
    final all = _allMatchingApps;
    if (_screenState == .empty) return const [];
    return all.take(_loadedCount).toList();
  }

  bool get _hasMore =>
      _screenState != .empty && _loadedCount < _allMatchingApps.length;

  void _selectCategorySlug(String? slug) {
    if (_selectedCategorySlug == slug) return;
    _paginationTimer?.cancel();
    setState(() {
      _selectedCategorySlug = slug;
      _loadedCount = _pageSize;
      _isLoadingMore = false;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
  }

  void _loadNextPage() {
    if (_isLoadingMore || !_hasMore || _screenState == .loading) return;
    _paginationTimer?.cancel();
    setState(() {
      _isLoadingMore = true;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
    _paginationTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _loadedCount = (_loadedCount + _pageSize).clamp(
          0,
          _allMatchingApps.length,
        );
        _isLoadingMore = false;
      });
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_screenState == .content &&
        !_isLoadingMore &&
        _hasMore &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      _loadNextPage();
    }
    return false;
  }

  Future<void> _onRefresh() async {
    _paginationTimer?.cancel();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _screenState = .content;
        _loadedCount = _pageSize;
        _isLoadingMore = false;
      });
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppSearchScreen(category: _activeCategory),
      ),
    );
  }

  void _openCategories() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final allApps = _allMatchingApps;
    final apps = _screenState == .loading ? allApps : _pagedApps;
    final totalCount = _screenState == .empty ? 0 : allApps.length;
    final hasPaginationError = _screenState == .paginationError;

    final Widget list = SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        widget.category == null ? 0.0 : 4.0,
        padding.right + 8.0,
        0.0,
      ),
      sliver: SliverPassthrough(
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
          child: BoxToSliverPassthrough(
            sliver: SliverList.separated(
              itemCount: apps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 2.0),
              itemBuilder: (context, index) {
                final app = apps[index];
                return _AppListItem(
                  key: ValueKey(app.id),
                  app: app,
                  isFirst: index == 0,
                  isLast: index == apps.length - 1,
                  onTap: () => _openAppDetail(app),
                );
              },
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(0.0, 0.0, 0.0, padding.bottom + 8.0),
        child: DefaultPullToRefresh(
          onRefresh: _onRefresh,
          builder: (context, controller) =>
              NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: CustomScrollView(
                  physics: AlwaysScrollableScrollPhysics(
                    parent: controller.createScrollPhysics(),
                  ),
                  slivers: [
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) {
                        final appBarActions = <Widget>[
                          _SearchButton(onPressed: _openSearch),
                          _ScreenStateMenu(
                            current: _screenState,
                            states: const [
                              .content,
                              .loading,
                              .empty,
                              .paginationError,
                              .error,
                            ],
                            extraActions: [
                              if (widget.category == null)
                                (
                                  label: "Restart app bar animation",
                                  icon: MaterialSymbols.replay_rounded,
                                  onPressed: () =>
                                      setState(() => _appBarRestartCount += 1),
                                ),
                            ],
                            onChanged: (state) {
                              _paginationTimer?.cancel();
                              setState(() {
                                _screenState = state;
                                _isLoadingMore = false;
                                if (state == .paginationError) {
                                  _loadedCount = _pageSize;
                                }
                              });
                            },
                          ),
                        ];
                        final bottom = _buildPullToRefreshBottom(
                          context,
                          controller,
                        );
                        return switch (widget.category) {
                          final category? => _PrototypeAppBar(
                            leading: _BackIconButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            title: Text(
                              category.name,
                              style: typescaleTheme.titleLarge.toTextStyle(
                                color: colorTheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                            actions: appBarActions,
                            bottom: bottom,
                          ),
                          null => _AnimatedHomeAppBar(
                            restartTrigger: _appBarRestartCount,
                            actions: appBarActions,
                            bottom: bottom,
                          ),
                        };
                      },
                    ),
                    ...switch (_screenState) {
                      .error => [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorStateView(
                            onRetry: () =>
                                setState(() => _screenState = .content),
                          ),
                        ),
                      ],
                      .content || .loading || .empty || .paginationError => [
                        if (widget.category == null) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 16.0,
                                4.0,
                                padding.right + 16.0,
                                4.0,
                              ),
                              child: Flex.horizontal(
                                spacing: 12.0,
                                children: [
                                  Flexible.tight(
                                    child: Text(
                                      _screenState == .loading
                                          ? "Apps"
                                          : "Apps · $totalCount",
                                      style: typescaleTheme
                                          .titleMediumEmphasized
                                          .toTextStyle(
                                            color: colorTheme.onSurface,
                                          ),
                                    ),
                                  ),
                                  SizedTouchTarget(
                                    minimumSize: const .square(48.0),
                                    child: TextButton(
                                      style:
                                          LegacyThemeFactory.createButtonStyle(
                                            colorTheme: colorTheme,
                                            elevationTheme: elevationTheme,
                                            shapeTheme: shapeTheme,
                                            stateTheme: stateTheme,
                                            typescaleTheme: typescaleTheme,
                                            size: .extraSmall,
                                            color: .text,
                                            tapTargetSize: .shrinkWrap,
                                          ),
                                      onPressed: _openCategories,
                                      child: const Flex.horizontal(
                                        mainAxisSize: .min,
                                        spacing: 4.0,
                                        children: [
                                          Icon(
                                            MaterialSymbols.category_rounded,
                                            fill: 1.0,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                          Text("Categories"),
                                          Icon(
                                            MaterialSymbols
                                                .chevron_forward_rounded,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: 44.0,
                              child: ListView(
                                scrollDirection: .horizontal,
                                padding: .fromLTRB(
                                  padding.left + 12.0,
                                  0.0,
                                  padding.right + 12.0,
                                  8.0,
                                ),
                                children: [
                                  _CategoryFilterChip(
                                    label: "All",
                                    selected: _selectedCategorySlug == null,
                                    onPressed: () => _selectCategorySlug(null),
                                  ),
                                  for (final category in _categories) ...[
                                    const SizedBox(width: 8.0),
                                    _CategoryFilterChip(
                                      label: category.name,
                                      selected:
                                          _selectedCategorySlug ==
                                          category.slug,
                                      onPressed: () =>
                                          _selectCategorySlug(category.slug),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (apps.isEmpty && _screenState != .loading)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Align.center(
                              child: Text(
                                "No apps found.",
                                style: typescaleTheme.bodyLarge.toTextStyle(
                                  color: colorTheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else ...[
                          ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) => SliverSkeletonizer(
                              enabled:
                                  _screenState == .loading ||
                                  controller.isRefreshing,
                              child: list,
                            ),
                          ),
                          if (_screenState != .loading)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: .fromLTRB(
                                  padding.left,
                                  0.0,
                                  padding.right,
                                  0.0,
                                ),
                                child: _PaginationFooter(
                                  isLoadingMore: _isLoadingMore,
                                  hasError: hasPaginationError,
                                  hasMore: _hasMore,
                                  onLoadMore: _loadNextPage,
                                ),
                              ),
                            ),
                        ],
                      ],
                    },
                  ],
                ),
              ),
        ),
      ),
    );
  }
}

class const _CategoryFilterChip({
  required final String label,
  required final bool selected,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: LegacyThemeFactory.createButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          typescaleTheme: typescaleTheme,
          size: .extraSmall,
          shape: .round,
          color: selected ? .tonal : .outlined,
          isSelected: selected,
          selectedShape: .round,
          selectedContainerColor: colorTheme.secondaryContainer,
          selectedContentColor: colorTheme.onSecondaryContainer,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2b. App Search View (mirrors AppSearchBloc: recent queries, debounce,
//     pagination, loading/error/retry, expanded AppBarWithSearch visuals)
// ---------------------------------------------------------------------------

class AppSearchScreen extends StatefulWidget {
  const new({super.key, this.category});

  final PrototypeCategory? category;

  @override
  State<AppSearchScreen> createState() => _AppSearchScreenState();
}

class _AppSearchScreenState extends State<AppSearchScreen> {
  static const _pageSize = 5;
  static const _maximumRecentQueries = 10;

  final _searchController = TextEditingController();
  String _inputText = "";
  String _committedQuery = "";
  late List<String> _recentQueries;
  _ScreenState _screenState = .content;
  bool _isSearching = false;
  int _loadedCount = _pageSize;
  bool _isLoadingMore = false;
  Timer? _debounceTimer;
  Timer? _paginationTimer;

  @override
  void initState() {
    super.initState();
    _recentQueries = switch (widget.category) {
      final category? =>
        _apps
            .where((app) => app.categoryId == category.id)
            .map((app) => app.name)
            .take(2)
            .toList(),
      null => ["ITMO", "Finance", "Maps"],
    };
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<PrototypeAppItem> get _scopedApps => switch (widget.category) {
    final category? =>
      _apps.where((app) => app.categoryId == category.id).toList(),
    null => _apps,
  };

  List<PrototypeAppItem> get _allResults {
    final q = _committedQuery.trim().toLowerCase();
    if (q.isEmpty || _screenState == .empty) return const [];
    return _scopedApps.where((app) {
      final category = _categoryById(app.categoryId);
      return app.name.toLowerCase().contains(q) ||
          app.developer.toLowerCase().contains(q) ||
          app.packageName.toLowerCase().contains(q) ||
          app.shortDescription.toLowerCase().contains(q) ||
          app.fullDescription.toLowerCase().contains(q) ||
          category.name.toLowerCase().contains(q);
    }).toList();
  }

  List<PrototypeAppItem> get _pagedResults =>
      _allResults.take(_loadedCount).toList();

  bool get _hasMore => _loadedCount < _allResults.length;

  void _recordRecentQuery(String query) {
    final normalized = query.toLowerCase();
    final updated = <String>[
      query,
      for (final item in _recentQueries)
        if (item.toLowerCase() != normalized) item,
    ];
    _recentQueries = updated.length > _maximumRecentQueries
        ? updated.sublist(0, _maximumRecentQueries)
        : updated;
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _inputText = value;
        _committedQuery = "";
        _isSearching = false;
        _isLoadingMore = false;
        _loadedCount = _pageSize;
        if (_screenState == .paginationError) {
          _screenState = .content;
        }
      });
      return;
    }

    setState(() {
      _inputText = value;
      _isSearching = true;
      _isLoadingMore = false;
    });
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _committedQuery = trimmed;
        _loadedCount = _pageSize;
        _isSearching = false;
      });
    });
  }

  void _submitQuery(String value) {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _clearQuery();
      return;
    }
    _searchController
      ..text = trimmed
      ..selection = TextSelection.collapsed(offset: trimmed.length);
    setState(() {
      _inputText = trimmed;
      _committedQuery = trimmed;
      _loadedCount = _pageSize;
      _isSearching = false;
      _isLoadingMore = false;
      if (_screenState == .error || _screenState == .paginationError) {
        _screenState = .content;
      }
      _recordRecentQuery(trimmed);
    });
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    _searchController.clear();
    setState(() {
      _inputText = "";
      _committedQuery = "";
      _loadedCount = _pageSize;
      _isSearching = false;
      _isLoadingMore = false;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
  }

  void _removeRecentQuery(String query) {
    setState(() {
      _recentQueries = [
        for (final item in _recentQueries)
          if (item != query) item,
      ];
    });
  }

  void _clearRecentQueries() {
    setState(() => _recentQueries = const []);
  }

  void _loadNextPage() {
    if (_isLoadingMore || !_hasMore) return;
    _paginationTimer?.cancel();
    setState(() {
      _isLoadingMore = true;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
    _paginationTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _loadedCount = (_loadedCount + _pageSize).clamp(0, _allResults.length);
        _isLoadingMore = false;
      });
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_screenState == .content &&
        !_isSearching &&
        !_isLoadingMore &&
        _hasMore &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      _loadNextPage();
    }
    return false;
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = DefaultTextStyle.of(context).style;
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final trimmedQuery = _committedQuery.trim();
    final hasQuery = _inputText.trim().isNotEmpty;
    final allResults = _allResults;
    final results = _pagedResults;
    final isLoading = _screenState == .loading || _isSearching;

    const searchBarHeight = 56.0;
    final inputTextStyle = defaultTextStyle.merge(
      typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
    );
    final inputTextLineHeight =
        (inputTextStyle.fontSize ?? 0.0) * (inputTextStyle.height ?? 0.0);
    final inputVerticalPadding = clampDouble(
      (searchBarHeight - inputTextLineHeight) / 2.0,
      0.0,
      searchBarHeight,
    );

    return Scaffold(
      backgroundColor: colorTheme.surfaceContainerLow,
      body: Flex.vertical(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: .fromLTRB(
              padding.left + 12.0,
              padding.top + 4.0,
              padding.right + 12.0,
              4.0,
            ),
            child: SearchBarContainer(
              height: searchBarHeight,
              color: colorTheme.surfaceContainerHigh,
              child: Flex.horizontal(
                children: [
                  Padding(
                    padding: const .symmetric(horizontal: 8.0),
                    child: SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: IconButton(
                        style: LegacyThemeFactory.createIconButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          color: .standard,
                          tapTargetSize: .shrinkWrap,
                        ),
                        tooltip: "Back",
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          MaterialSymbols.chevron_backward_rounded,
                        ),
                      ),
                    ),
                  ),
                  Flexible.tight(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      clipBehavior: .hardEdge,
                      maxLines: 1,
                      style: inputTextStyle,
                      textAlign: .start,
                      textAlignVertical: .center,
                      textInputAction: .search,
                      textCapitalization: .none,
                      keyboardType: .text,
                      onChanged: _onQueryChanged,
                      onSubmitted: _submitQuery,
                      decoration: InputDecoration(
                        border: .none,
                        hintText: switch (widget.category) {
                          final category? => "Search in ${category.name}",
                          null => "Search apps",
                        },
                        hintStyle: typescaleTheme.bodyLarge.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: .infinity,
                          maxWidth: .infinity,
                          minHeight: searchBarHeight,
                          maxHeight: searchBarHeight,
                        ),
                        contentPadding: .symmetric(
                          vertical: inputVerticalPadding,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const .symmetric(horizontal: 8.0),
                    child: Flex.horizontal(
                      mainAxisSize: .min,
                      spacing: 8.0,
                      children: [
                        if (_inputText.isNotEmpty)
                          SizedTouchTarget(
                            minimumSize: const .square(48.0),
                            child: IconButton(
                              style: LegacyThemeFactory.createIconButtonStyle(
                                colorTheme: colorTheme,
                                elevationTheme: elevationTheme,
                                shapeTheme: shapeTheme,
                                stateTheme: stateTheme,
                                color: .standard,
                                tapTargetSize: .shrinkWrap,
                              ),
                              tooltip: "Clear search",
                              onPressed: _clearQuery,
                              icon: const Icon(MaterialSymbols.clear_rounded),
                            ),
                          ),
                        _ScreenStateMenu(
                          current: _screenState,
                          states: const [
                            .content,
                            .loading,
                            .empty,
                            .paginationError,
                            .error,
                          ],
                          onChanged: (state) {
                            _debounceTimer?.cancel();
                            _paginationTimer?.cancel();
                            setState(() {
                              _screenState = state;
                              _isSearching = false;
                              _isLoadingMore = false;
                              if (state == .paginationError) {
                                _loadedCount = _pageSize;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Flexible.tight(
            child: switch (_screenState) {
              .error => _ErrorStateView(
                onRetry: () {
                  setState(() => _screenState = .content);
                  if (trimmedQuery.isNotEmpty) {
                    _submitQuery(trimmedQuery);
                  }
                },
              ),
              _ when isLoading => CustomScrollView(
                slivers: [
                  SliverSkeletonizer(
                    enabled: true,
                    child: SliverPadding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        4.0,
                        padding.right + 8.0,
                        0.0,
                      ),
                      sliver: SliverList.separated(
                        itemCount: 4,
                        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                        itemBuilder: (context, index) => _AppListItem(
                          app: _apps[index],
                          isFirst: index == 0,
                          isLast: index == 3,
                          onTap: () {},
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(height: 8.0 + padding.bottom),
                  ),
                ],
              ),
              _ when !hasQuery =>
                _recentQueries.isEmpty || _screenState == .empty
                    ? Align.center(
                        child: Padding(
                          padding: const .all(24.0),
                          child: Flex.vertical(
                            mainAxisSize: .min,
                            crossAxisAlignment: .center,
                            spacing: 12.0,
                            children: [
                              SearchSparkIcon(
                                opticalSize: 32.0,
                                size: 32.0,
                                color: colorTheme.onSurfaceVariant,
                              ),
                              Text(
                                switch (widget.category) {
                                  final category? =>
                                    "Search in ${category.name} by name, "
                                        "developer, or description.",
                                  null =>
                                    "Search apps by name, developer, "
                                        "or description.",
                                },
                                style: typescaleTheme.bodyLarge.toTextStyle(
                                  color: colorTheme.onSurfaceVariant,
                                ),
                                textAlign: .center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 24.0,
                                8.0,
                                padding.right + 16.0,
                                4.0,
                              ),
                              child: Flex.horizontal(
                                spacing: 8.0,
                                children: [
                                  Flexible.tight(
                                    child: Text(
                                      "Recent searches",
                                      style: typescaleTheme.titleSmall
                                          .toTextStyle(
                                            color: colorTheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  SizedTouchTarget(
                                    minimumSize: const .square(48.0),
                                    child: TextButton(
                                      style:
                                          LegacyThemeFactory.createButtonStyle(
                                            colorTheme: colorTheme,
                                            elevationTheme: elevationTheme,
                                            shapeTheme: shapeTheme,
                                            stateTheme: stateTheme,
                                            typescaleTheme: typescaleTheme,
                                            size: .extraSmall,
                                            color: .text,
                                            tapTargetSize: .shrinkWrap,
                                          ),
                                      onPressed: _clearRecentQueries,
                                      child: const Text("Clear all"),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: .fromLTRB(
                              padding.left + 8.0,
                              0.0,
                              padding.right + 8.0,
                              0.0,
                            ),
                            sliver: SliverList.separated(
                              itemCount: _recentQueries.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 2.0),
                              itemBuilder: (context, index) {
                                final recentQuery = _recentQueries[index];
                                return ListItemContainer(
                                  isFirst: index == 0,
                                  isLast: index == _recentQueries.length - 1,
                                  containerColor: const .all(
                                    Colors.transparent,
                                  ),
                                  child: ListItemInteraction(
                                    onTap: () => _submitQuery(recentQuery),
                                    child: ListItemLayout(
                                      leading: SizedBox.square(
                                        dimension: 32.0,
                                        child: Surface(
                                          shape: shapeTheme.applyCorner(
                                            corner: shapeTheme.cornerFull,
                                          ),
                                          color:
                                              colorTheme.surfaceContainerHigh,
                                          child: const Icon(
                                            MaterialSymbols.history_rounded,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                        ),
                                      ),
                                      label: Text(
                                        recentQuery,
                                        maxLines: 1,
                                        overflow: .ellipsis,
                                      ),
                                      trailing: SizedTouchTarget(
                                        minimumSize: const .square(48.0),
                                        child: IconButton(
                                          style:
                                              LegacyThemeFactory.createIconButtonStyle(
                                                colorTheme: colorTheme,
                                                elevationTheme: elevationTheme,
                                                shapeTheme: shapeTheme,
                                                stateTheme: stateTheme,
                                                color: .standard,
                                                size: .extraSmall,
                                                tapTargetSize: .shrinkWrap,
                                              ),
                                          tooltip: "Remove recent search",
                                          onPressed: () =>
                                              _removeRecentQuery(recentQuery),
                                          icon: const Icon(
                                            MaterialSymbols.close_rounded,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(height: 8.0 + padding.bottom),
                          ),
                        ],
                      ),
              _ when results.isEmpty => Align.center(
                child: Padding(
                  padding: const .all(24.0),
                  child: Flex.vertical(
                    mainAxisSize: .min,
                    crossAxisAlignment: .center,
                    spacing: 12.0,
                    children: [
                      SearchSparkIcon(
                        opticalSize: 32.0,
                        size: 32.0,
                        color: colorTheme.onSurfaceVariant,
                      ),
                      Text(
                        'No apps found for "$trimmedQuery".',
                        style: typescaleTheme.bodyLarge.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                        textAlign: .center,
                      ),
                    ],
                  ),
                ),
              ),
              _ => NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: .fromLTRB(
                          padding.left + 16.0,
                          8.0,
                          padding.right + 16.0,
                          8.0,
                        ),
                        child: Text(
                          allResults.length == 1
                              ? "1 result"
                              : "${allResults.length} results",
                          style: typescaleTheme.titleSmall.toTextStyle(
                            color: colorTheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        0.0,
                        padding.right + 8.0,
                        0.0,
                      ),
                      sliver: SliverList.separated(
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                        itemBuilder: (context, index) {
                          final app = results[index];
                          return _AppListItem(
                            key: ValueKey(app.id),
                            app: app,
                            isFirst: index == 0,
                            isLast: index == results.length - 1,
                            onTap: () => _openAppDetail(app),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: .fromLTRB(
                          padding.left,
                          0.0,
                          padding.right,
                          8.0 + padding.bottom,
                        ),
                        child: _PaginationFooter(
                          isLoadingMore: _isLoadingMore,
                          hasError: _screenState == .paginationError,
                          hasMore: _hasMore,
                          onLoadMore: _loadNextPage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class const _AppListItem({
  super.key,
  required final PrototypeAppItem app,
  final bool isFirst = false,
  final bool isLast = false,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = _InstallStoreScope.of(context);
    final status = store.statusOf(app.packageName);
    final hasUpdate = store.hasUpdateAvailable(app);
    final category = _categoryById(app.categoryId);
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final (subtitleText, subtitleColor) = switch (status) {
      _InstallPending(:final previousInstalled) => (
        previousInstalled != null ? "Waiting to update..." : "Pending...",
        colorTheme.primary,
      ),
      _InstallDownloading(:final progress, :final previousInstalled) => (
        "${previousInstalled != null ? "Updating" : "Downloading"} · ${(progress * 100).round()}%",
        colorTheme.primary,
      ),
      _InstallInstalling(:final previousInstalled) => (
        previousInstalled != null ? "Updating..." : "Installing...",
        colorTheme.primary,
      ),
      _InstallUninstalling() => (
        "Uninstalling...",
        colorTheme.onSurfaceVariant,
      ),
      _InstallFailed() => ("Installation failed", colorTheme.error),
      _ => (app.shortDescription, colorTheme.onSurfaceVariant),
    };

    return ListItemContainer(
      isFirst: isFirst,
      isLast: isLast,
      child: ListItemInteraction(
        onTap: onTap,
        child: ListItemLayout(
          leading: _AppIconTile(app: app, size: 56.0),
          label: Flex.vertical(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Flex.horizontal(
                spacing: 8.0,
                crossAxisAlignment: .center,
                children: [
                  Flexible.loose(
                    child: Text(
                      app.name,
                      style: typescaleTheme.titleLargeEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),
                  Text(
                    "${category.name} · ${app.ageRatingLabel}",
                    style: typescaleTheme.bodySmall.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ],
              ),
              const SizedBox(height: 2.0),
              Text(
                subtitleText,
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: subtitleColor,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ],
          ),
          trailing: Skeleton.ignore(
            child: switch (status) {
              _InstallPending() ||
              _InstallDownloading() ||
              _InstallInstalling() ||
              _InstallUninstalling() => const _ListItemLoadingIndicator(
                size: 24.0,
              ),
              _InstallInstalled() when hasUpdate => SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .small,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: () => store.install(app),
                  child: const Text("Update"),
                ),
              ),
              _InstallInstalled() => SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .small,
                    color: .filled,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: () => store.openApp(app),
                  child: const Text("Open"),
                ),
              ),
              _ => const Icon(MaterialSymbols.chevron_forward_rounded),
            },
          ),
        ),
      ),
    );
  }
}

class const _ListItemLoadingIndicator({
  super.key,
  final double? size,
  final Color? color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = this.size ?? iconTheme.size;
    final color = this.color ?? iconTheme.color;
    return SizedBox.square(
      dimension: size,
      child: OverflowBox(
        maxWidth: size,
        maxHeight: size,
        child: SizedBox.square(
          dimension: _activeIndicatorScale * size,
          child: LoadingIndicatorTheme.mergeWithData(
            data: .from(activeIndicatorColor: .all(color)),
            child: const LoadingIndicator(
              progress: null,
              containment: .uncontained,
            ),
          ),
        ),
      ),
    );
  }

  static const _activeIndicatorScale = 48.0 / 38.0;
}

class const _AppMetricBadge({required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Skeleton.unite(
      child: SizedBox(
        height: 24.0,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerSmall),
          color: colorTheme.surfaceContainerLow,
          child: Padding(
            padding: const .symmetric(horizontal: 8.0),
            child: Align.center(
              widthFactor: 1.0,
              child: DefaultTextStyle.merge(
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                child: IconTheme.mergeWithData(
                  data: .from(
                    color: colorTheme.onSurfaceVariant,
                    size: 16.0,
                    opticalSize: 16.0,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Categories Screen
// ---------------------------------------------------------------------------

class CategoriesScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  _ScreenState _screenState = .content;

  List<PrototypeCategory> get _visibleCategories =>
      _screenState == .empty ? const [] : _categories;

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openCategory(PrototypeCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoreScreen(category: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final categories = _visibleCategories;

    Widget buildCategoryList(List<PrototypeCategory> items) => SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        4.0,
        padding.right + 8.0,
        padding.bottom + 16.0,
      ),
      sliver: SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
        itemBuilder: (context, index) {
          final category = items[index];
          final count = category.appsCount;
          return ListItemContainer(
            isFirst: index == 0,
            isLast: index == items.length - 1,
            child: ListItemInteraction(
              onTap: () => _openCategory(category),
              child: ListItemLayout(
                leading: Skeleton.unite(
                  child: SizedBox.square(
                    dimension: 40.0,
                    child: Surface(
                      clipBehavior: .antiAlias,
                      shape: shapeTheme.applyCorner(
                        corner: shapeTheme.cornerFull,
                      ),
                      color: colorTheme.secondaryContainer,
                      child: Align.center(
                        child: Icon(
                          _categoryIconForSlug(category.slug),
                          size: 20.0,
                          opticalSize: 20.0,
                          color: colorTheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
                label: Text(category.name),
                supporting: Text(count == 1 ? "1 app" : "$count apps"),
                trailing: const Skeleton.ignore(
                  child: Icon(MaterialSymbols.chevron_right_rounded),
                ),
              ),
            ),
          );
        },
      ),
    );

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _PrototypeAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Categories",
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  _ScreenStateMenu(
                    current: _screenState,
                    states: const [.content, .loading, .empty, .error],
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading || .empty || .paginationError => [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final isLoading =
                        _screenState == .loading || controller.isRefreshing;
                    if (!isLoading && categories.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align.center(
                          child: Text(
                            "No categories available.",
                            style: typescaleTheme.bodyLarge.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverSkeletonizer(
                      enabled: isLoading,
                      child: buildCategoryList(
                        isLoading ? _categories : categories,
                      ),
                    );
                  },
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. App Detail Screen (mirrors AppDetailBloc + AppBuild + AppInstallBloc)
// ---------------------------------------------------------------------------

class AppDetailScreen extends StatefulWidget {
  const new({super.key, required this.app});

  final PrototypeAppItem app;

  @override
  State<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends State<AppDetailScreen> {
  _ScreenState _screenState = .content;
  late final List<PrototypeAppBuild> _latestBuilds;
  late final PrototypeAppBuild? _recommendedBuild;
  PrototypeAppBuild? _selectedBuild;

  @override
  void initState() {
    super.initState();
    _latestBuilds = _latestBuildsForApp(widget.app.id);
    _recommendedBuild = _selectRecommendedBuild(_latestBuilds);
    _selectedBuild = _recommendedBuild;
  }

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openScreenshots(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullscreenScreenshotsScreen(
          app: widget.app,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _openSimilarApp(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final app = widget.app;
    final category = _categoryById(app.categoryId);
    final similarApps = _similarAppsFor(app);
    final activeBuild = _selectedBuild;

    final Widget detailContent = SliverList.list(
      children: [
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            4.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                spacing: 16.0,
                children: [
                  Flex.horizontal(
                    crossAxisAlignment: .start,
                    spacing: 16.0,
                    children: [
                      _AppIconTile(app: app, size: 76.0),
                      Flexible.tight(
                        child: Flex.vertical(
                          crossAxisAlignment: .start,
                          spacing: 4.0,
                          children: [
                            Text(
                              app.name,
                              style: typescaleTheme.headlineSmallEmphasized
                                  .toTextStyle(color: colorTheme.onSurface),
                            ),
                            Text(
                              app.developer,
                              style: typescaleTheme.titleSmall.toTextStyle(
                                color: colorTheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 6.0,
                              children: [
                                _MetaBadge(label: category.name),
                                _MetaBadge(label: app.ageRatingLabel),
                                if (activeBuild != null) ...[
                                  _MetaBadge(
                                    label: "v${activeBuild.versionName}",
                                  ),
                                  _MetaBadge(
                                    label: _formatBytes(
                                      activeBuild.sizeInBytes,
                                    ),
                                  ),
                                  _MetaBadge(label: activeBuild.architecture),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Skeleton.unite(
                    child: _InstallActionButton(
                      app: app,
                      selectedBuild: activeBuild,
                      compact: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (app.screenshotCount > 0) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Screenshots",
                style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                  color: colorTheme.onSurface,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 220.0,
            child: ListView.separated(
              scrollDirection: .horizontal,
              padding: .fromLTRB(
                padding.left + 8.0,
                0.0,
                padding.right + 8.0,
                0.0,
              ),
              itemCount: app.screenshotCount,
              separatorBuilder: (_, _) => const SizedBox(width: 8.0),
              itemBuilder: (context, index) => _ScreenshotPreviewCard(
                app: app,
                index: index,
                onTap: () => _openScreenshots(index),
              ),
            ),
          ),
          const SizedBox(height: 16.0),
        ],
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            0.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .start,
                spacing: 8.0,
                children: [
                  Skeleton.keep(
                    child: Text(
                      "About this app",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    app.shortDescription,
                    style: typescaleTheme.bodyLarge.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                  ),
                  Text(
                    app.fullDescription,
                    style: typescaleTheme.bodyMedium.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            0.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .start,
                spacing: 10.0,
                children: [
                  Skeleton.keep(
                    child: Text(
                      "App info & builds",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  _DetailInfoRow(label: "Package", value: app.packageName),
                  _DetailInfoRow(label: "Category", value: category.name),
                  _DetailInfoRow(
                    label: "Age rating",
                    value: app.ageRatingLabel,
                  ),
                  if (activeBuild != null) ...[
                    _DetailInfoRow(
                      label: "Version",
                      value:
                          "${activeBuild.versionName} (${activeBuild.versionCode})",
                    ),
                    _DetailInfoRow(
                      label: "Architecture",
                      value: activeBuild.architecture,
                    ),
                    _DetailInfoRow(
                      label: "APK file",
                      value: activeBuild.fileName,
                    ),
                    _DetailInfoRow(
                      label: "Download size",
                      value: _formatBytes(activeBuild.sizeInBytes),
                    ),
                    _DetailInfoRow(
                      label: "Released",
                      value: _formatReleaseDate(activeBuild.createdAt),
                    ),
                  ] else
                    Text(
                      "No compatible APK builds available for this device.",
                      style: typescaleTheme.bodyMedium.toTextStyle(
                        color: colorTheme.error,
                      ),
                    ),
                  if (_latestBuilds.length > 1) ...[
                    const SizedBox(height: 4.0),
                    Skeleton.keep(
                      child: Text(
                        "Available architectures",
                        style: typescaleTheme.labelLarge.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        for (final build in _latestBuilds)
                          SizedTouchTarget(
                            minimumSize: const .square(48.0),
                            child: FilledButton(
                              style: LegacyThemeFactory.createButtonStyle(
                                colorTheme: colorTheme,
                                elevationTheme: elevationTheme,
                                shapeTheme: shapeTheme,
                                stateTheme: stateTheme,
                                typescaleTheme: typescaleTheme,
                                size: .extraSmall,
                                shape: .round,
                                color: build.id == activeBuild?.id
                                    ? .tonal
                                    : .outlined,
                                isSelected: build.id == activeBuild?.id,
                                selectedShape: .round,
                                selectedContainerColor:
                                    colorTheme.secondaryContainer,
                                selectedContentColor:
                                    colorTheme.onSecondaryContainer,
                                tapTargetSize: .shrinkWrap,
                              ),
                              onPressed: () =>
                                  setState(() => _selectedBuild = build),
                              child: Text(
                                build.id == _recommendedBuild?.id
                                    ? "${build.architecture} (Recommended)"
                                    : build.architecture,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (similarApps.isNotEmpty) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Similar apps",
                style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                  color: colorTheme.onSurface,
                ),
              ),
            ),
          ),
          Padding(
            padding: .only(bottom: padding.bottom + 24.0),
            child: SizedBox(
              height: 196.0,
              child: ListView.separated(
                scrollDirection: .horizontal,
                padding: .fromLTRB(
                  padding.left + 8.0,
                  0.0,
                  padding.right + 8.0,
                  0.0,
                ),
                itemCount: similarApps.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8.0),
                itemBuilder: (context, index) {
                  final similar = similarApps[index];
                  return _SimilarAppCard(
                    app: similar,
                    onTap: () => _openSimilarApp(similar),
                  );
                },
              ),
            ),
          ),
        ] else
          SizedBox(height: padding.bottom + 8.0),
      ],
    );

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _PrototypeAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  app.name,
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  _ScreenStateMenu(
                    current: _screenState,
                    states: const [.content, .loading, .error],
                    extraActions: [
                      (
                        label: "Simulate update available",
                        icon: MaterialSymbols.system_update_rounded,
                        onPressed: () => _InstallStoreScope.of(
                          context,
                        ).simulateUpdateAvailable(app),
                      ),
                      (
                        label: "Simulate install failure",
                        icon: MaterialSymbols.warning_rounded,
                        onPressed: () => _InstallStoreScope.of(context)
                            .simulateFailure(
                              app.packageName,
                              "Installation failed: network connection interrupted.",
                            ),
                      ),
                    ],
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading || .empty || .paginationError => [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SliverSkeletonizer(
                    enabled:
                        _screenState == .loading || controller.isRefreshing,
                    child: detailContent,
                  ),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class const _DetailInfoRow({
  required final String label,
  required final String value,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Flex.horizontal(
      crossAxisAlignment: .start,
      spacing: 12.0,
      children: [
        SizedBox(
          width: 112.0,
          child: Skeleton.keep(
            child: Text(
              label,
              style: typescaleTheme.bodySmall.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Flexible.tight(
          child: Text(
            value,
            style: typescaleTheme.bodyMedium.toTextStyle(
              color: colorTheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class const _MetaBadge({required final String label}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Skeleton.unite(
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shapeTheme.applyCorner(corner: shapeTheme.cornerSmall),
        color: colorTheme.surfaceContainerHighest,
        child: Padding(
          padding: const .symmetric(horizontal: 8.0, vertical: 4.0),
          child: Text(
            label,
            style: typescaleTheme.labelSmall.toTextStyle(
              color: colorTheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class const _ScreenshotPreviewCard({
  required final PrototypeAppItem app,
  required final int index,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);
    return Skeleton.unite(
      child: SizedBox(
        width: 132.0,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shape,
          color: app.color.withValues(alpha: 0.14),
          child: InkWell(
            customBorder: shape,
            overlayColor: WidgetStateLayerColor(
              color: WidgetStatePropertyAll(app.color),
              opacity: stateTheme.asWidgetStateLayerOpacity,
            ),
            onTap: onTap,
            child: Padding(
              padding: const .all(12.0),
              child: Flex.vertical(
                mainAxisAlignment: .center,
                crossAxisAlignment: .center,
                spacing: 8.0,
                children: [
                  Icon(
                    app.icon,
                    size: 36.0,
                    opticalSize: 36.0,
                    color: app.color,
                  ),
                  Text(
                    "Screenshot ${index + 1}",
                    style: typescaleTheme.labelMedium.toTextStyle(
                      color: app.color,
                    ),
                    textAlign: .center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _SimilarAppCard({
  required final PrototypeAppItem app,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);
    return SizedBox(
      width: 160.0,
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shape,
        color: colorTheme.surface,
        child: InkWell(
          customBorder: shape,
          overlayColor: WidgetStateLayerColor(
            color: WidgetStatePropertyAll(colorTheme.onSurface),
            opacity: stateTheme.asWidgetStateLayerOpacity,
          ),
          onTap: onTap,
          child: Padding(
            padding: const .all(12.0),
            child: Flex.vertical(
              crossAxisAlignment: .start,
              children: [
                _AppIconTile(app: app, size: 48.0),
                const SizedBox(height: 10.0),
                Text(
                  app.name,
                  style: typescaleTheme.titleSmall.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                Text(
                  app.developer,
                  style: typescaleTheme.labelSmall.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                const Flexible.tight(child: SizedBox.shrink()),
                Skeleton.ignore(
                  child: SizedBox(
                    width: .infinity,
                    child: _InstallActionButton(app: app, compact: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Fullscreen Screenshots Screen (horizontal swipe + pinch/button zoom)
// ---------------------------------------------------------------------------

class FullscreenScreenshotsScreen extends StatefulWidget {
  const new({super.key, required this.app, required this.initialIndex});

  final PrototypeAppItem app;
  final int initialIndex;

  @override
  State<FullscreenScreenshotsScreen> createState() =>
      _FullscreenScreenshotsScreenState();
}

class _FullscreenScreenshotsScreenState
    extends State<FullscreenScreenshotsScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final darkColorTheme = ColorThemeData.fromSeed(
      sourceColor: .fromArgb(0xFF0277FF),
      brightness: .dark,
      contrastLevel: highContrast ? 1.0 : 0.0,
      variant: DynamicSchemeVariant.cmf,
      platform: DynamicSchemePlatform.phone,
      specVersion: DynamicSchemeSpecVersion.spec2026,
    );

    return ColorTheme.replaceWithData(
      data: darkColorTheme,
      child: Builder(
        builder: (context) {
          final colorTheme = ColorTheme.of(context);
          final elevationTheme = ElevationTheme.of(context);
          final shapeTheme = ShapeTheme.of(context);
          final stateTheme = StateTheme.of(context);
          final typescaleTheme = TypescaleTheme.of(context);
          final padding = MediaQuery.paddingOf(context);
          final app = widget.app;
          return Theme(
            data: LegacyThemeFactory.createTheme(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              scaffoldBackgroundColor: colorTheme.surfaceContainerLowest,
            ),
            child: DefaultLocalizedTextStyle(
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurface,
              ),
              child: Scaffold(
                body: Flex.vertical(
                  crossAxisAlignment: .stretch,
                  children: [
                    Padding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        padding.top,
                        padding.right + 16.0,
                        0.0,
                      ),
                      child: SizedBox(
                        height: 64.0,
                        child: Flex.horizontal(
                          spacing: 8.0,
                          children: [
                            _BackIconButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            Flexible.tight(
                              child: Text(
                                "${_currentIndex + 1} / ${app.screenshotCount}",
                                style: typescaleTheme.titleLarge.toTextStyle(
                                  color: colorTheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Flexible.tight(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: app.screenshotCount,
                        onPageChanged: (index) =>
                            setState(() => _currentIndex = index),
                        itemBuilder: (context, index) =>
                            _ZoomableScreenshotPage(app: app, index: index),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ZoomableScreenshotPage extends StatefulWidget {
  const new({required this.app, required this.index});

  final PrototypeAppItem app;
  final int index;

  @override
  State<_ZoomableScreenshotPage> createState() =>
      _ZoomableScreenshotPageState();
}

class _ZoomableScreenshotPageState extends State<_ZoomableScreenshotPage> {
  final _transformController = TransformationController();
  double _scale = 1.0;

  void _setScale(double next) {
    final clamped = next.clamp(1.0, 4.0);
    setState(() {
      _scale = clamped;
      _transformController.value = Matrix4.diagonal3Values(
        clamped,
        clamped,
        1.0,
      );
    });
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final app = widget.app;

    return Stack(
      children: [
        Align.center(
          child: InteractiveViewer(
            transformationController: _transformController,
            minScale: 1.0,
            maxScale: 4.0,
            onInteractionEnd: (_) => setState(
              () => _scale = _transformController.value.getMaxScaleOnAxis(),
            ),
            child: AspectRatio(
              aspectRatio: 9.0 / 16.0,
              child: Padding(
                padding: const .all(24.0),
                child: Surface(
                  clipBehavior: .antiAlias,
                  shape: shapeTheme.applyCorner(
                    corner: shapeTheme.cornerExtraLarge,
                  ),
                  color: app.color,
                  child: Flex.vertical(
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .center,
                    spacing: 12.0,
                    children: [
                      Icon(
                        app.icon,
                        size: 72.0,
                        opticalSize: 48.0,
                        color: Colors.white,
                      ),
                      Text(
                        app.name,
                        style: typescaleTheme.headlineSmallEmphasized
                            .toTextStyle(color: Colors.white),
                      ),
                      Text(
                        "Screenshot ${widget.index + 1}",
                        style: typescaleTheme.titleMedium.toTextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: padding.right + 16.0,
          bottom: padding.bottom + 24.0,
          child: Flex.horizontal(
            mainAxisSize: .min,
            spacing: 8.0,
            children: [
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Zoom out",
                  onPressed: _scale > 1.0
                      ? () => _setScale(_scale - 0.5)
                      : null,
                  icon: const Icon(MaterialSymbols.zoom_out_rounded),
                ),
              ),
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Zoom in",
                  onPressed: _scale < 4.0
                      ? () => _setScale(_scale + 0.5)
                      : null,
                  icon: const Icon(MaterialSymbols.zoom_in_rounded),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable UI components (App icon fallback + 7-state Download/Install button)
// ---------------------------------------------------------------------------

class const _AppIconTile({
  required final PrototypeAppItem app,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final corner = size >= 72.0
        ? shapeTheme.cornerLarge
        : shapeTheme.cornerMedium;
    return Skeleton.unite(
      child: SizedBox.square(
        dimension: size,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: corner),
          color: app.hasIcon ? app.color : colorTheme.surfaceContainerHigh,
          child: Align.center(
            child: Icon(
              app.hasIcon ? app.icon : MaterialSymbols.android_rounded,
              size: size * 0.52,
              opticalSize: (size * 0.52).clamp(20.0, 48.0),
              color: app.hasIcon ? Colors.white : colorTheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class const _InstallActionButton({
  required final PrototypeAppItem app,
  final PrototypeAppBuild? selectedBuild,
  required final bool compact,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final store = _InstallStoreScope.of(context);
    final status = store.statusOf(app.packageName);
    final targetBuild = selectedBuild ?? _recommendedBuildForApp(app.id);
    final hasUpdate = store.hasUpdateAvailable(app, build: targetBuild);

    ButtonStyle buttonStyle({
      required ButtonColor color,
      ButtonSize size = .small,
      Color? containerColor,
      Color? contentColor,
      Color? outlineColor,
    }) => LegacyThemeFactory.createButtonStyle(
      colorTheme: colorTheme,
      elevationTheme: elevationTheme,
      shapeTheme: shapeTheme,
      stateTheme: stateTheme,
      typescaleTheme: typescaleTheme,
      size: size,
      color: color,
      containerColor: containerColor,
      contentColor: contentColor,
      outlineColor: outlineColor,
      tapTargetSize: .shrinkWrap,
    );

    if (compact) {
      return SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: switch (status) {
          _InstallNotInstalled() => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: targetBuild != null
                ? () => store.install(app, build: targetBuild)
                : null,
            child: Text(targetBuild != null ? "Install" : "Unavailable"),
          ),
          _InstallPending() => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: () => store.cancel(app.packageName),
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.primary,
                  ),
                ),
                const Text("Cancel"),
              ],
            ),
          ),
          _InstallDownloading(:final progress) => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: () => store.cancel(app.packageName),
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2.0,
                    color: colorTheme.primary,
                  ),
                ),
                const Text("Cancel"),
              ],
            ),
          ),
          _InstallInstalling() => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: null,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                const Text("Installing"),
              ],
            ),
          ),
          _InstallInstalled() when hasUpdate => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: () => store.install(app, build: targetBuild),
            child: const Text("Update"),
          ),
          _InstallInstalled() => FilledButton(
            style: buttonStyle(color: .filled),
            onPressed: () => store.openApp(app),
            child: const Text("Open"),
          ),
          _InstallUninstalling() => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: null,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                const Text("Removing"),
              ],
            ),
          ),
          _InstallFailed() => FilledButton(
            style: buttonStyle(
              color: .tonal,
              containerColor: colorTheme.errorContainer,
              contentColor: colorTheme.onErrorContainer,
            ),
            onPressed: () => store.install(app, build: targetBuild),
            child: const Text("Retry"),
          ),
        },
      );
    }

    Widget buildProgressRow({
      required String leadingLabel,
      String? trailingLabel,
      required double? progress,
    }) => Flex.vertical(
      crossAxisAlignment: .stretch,
      spacing: 6.0,
      children: [
        Flex.horizontal(
          spacing: 8.0,
          children: [
            Flexible.tight(
              child: Text(
                leadingLabel,
                style: typescaleTheme.labelMedium.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            if (trailingLabel != null)
              Text(
                trailingLabel,
                style: typescaleTheme.labelMedium.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        LinearProgressIndicator(
          value: progress,
          color: colorTheme.primary,
          backgroundColor: colorTheme.surfaceContainerHighest,
        ),
      ],
    );

    Widget buildSplitActions({
      required String secondaryLabel,
      required VoidCallback? onSecondaryPressed,
      required String primaryLabel,
      required VoidCallback? onPrimaryPressed,
    }) => Flex.horizontal(
      spacing: 12.0,
      children: [
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: OutlinedButton(
              style: buttonStyle(color: .outlined, size: .medium),
              onPressed: onSecondaryPressed,
              child: Text(secondaryLabel),
            ),
          ),
        ),
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: FilledButton(
              style: buttonStyle(color: .filled, size: .medium),
              onPressed: onPrimaryPressed,
              child: Text(primaryLabel),
            ),
          ),
        ),
      ],
    );

    return switch (status) {
      _InstallNotInstalled() => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: buttonStyle(color: .filled, size: .medium),
          onPressed: targetBuild != null
              ? () => store.install(app, build: targetBuild)
              : null,
          child: Text(targetBuild != null ? "Install" : "Not compatible"),
        ),
      ),
      _InstallPending(:final build, :final previousInstalled) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: previousInstalled != null
                ? "Waiting to update..."
                : "Pending...",
            trailingLabel: _formatBytes(build.sizeInBytes),
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Cancel",
            onSecondaryPressed: () => store.cancel(app.packageName),
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      _InstallDownloading(
        :final build,
        :final progress,
        :final previousInstalled,
      ) =>
        Flex.vertical(
          crossAxisAlignment: .stretch,
          spacing: 12.0,
          children: [
            buildProgressRow(
              leadingLabel:
                  "${previousInstalled != null ? "Updating" : "Downloading"} · ${(progress * 100).round()}%",
              trailingLabel:
                  "${_formatBytes((build.sizeInBytes * progress).round())} / ${_formatBytes(build.sizeInBytes)}",
              progress: progress,
            ),
            buildSplitActions(
              secondaryLabel: "Cancel",
              onSecondaryPressed: () => store.cancel(app.packageName),
              primaryLabel: "Open",
              onPrimaryPressed: null,
            ),
          ],
        ),
      _InstallInstalling(:final previousInstalled) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: previousInstalled != null
                ? "Updating..."
                : "Installing...",
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Cancel",
            onSecondaryPressed: null,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      _InstallInstalled(:final versionName) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 8.0,
        children: [
          buildSplitActions(
            secondaryLabel: "Uninstall",
            onSecondaryPressed: () => store.uninstall(app.packageName),
            primaryLabel: hasUpdate ? "Update" : "Open",
            onPrimaryPressed: hasUpdate
                ? () => store.install(app, build: targetBuild)
                : () => store.openApp(app),
          ),
          Text(
            hasUpdate && targetBuild != null
                ? "Installed v$versionName · Update available (v${targetBuild.versionName})"
                : "Installed v$versionName",
            style: typescaleTheme.labelSmall.toTextStyle(
              color: colorTheme.onSurfaceVariant,
            ),
            textAlign: .center,
          ),
        ],
      ),
      _InstallUninstalling() => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(leadingLabel: "Uninstalling...", progress: null),
          buildSplitActions(
            secondaryLabel: "Uninstall",
            onSecondaryPressed: null,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      _InstallFailed(:final message, :final previousInstalled) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 10.0,
        children: [
          Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerMedium),
            color: colorTheme.errorContainer,
            child: Padding(
              padding: const .fromLTRB(12.0, 6.0, 4.0, 6.0),
              child: Flex.horizontal(
                spacing: 8.0,
                children: [
                  Icon(
                    MaterialSymbols.error_rounded,
                    size: 18.0,
                    opticalSize: 20.0,
                    color: colorTheme.onErrorContainer,
                  ),
                  Flexible.tight(
                    child: Text(
                      message,
                      style: typescaleTheme.bodySmall.toTextStyle(
                        color: colorTheme.onErrorContainer,
                      ),
                    ),
                  ),
                  SizedTouchTarget(
                    minimumSize: const .square(48.0),
                    child: IconButton(
                      style: LegacyThemeFactory.createIconButtonStyle(
                        colorTheme: colorTheme,
                        elevationTheme: elevationTheme,
                        shapeTheme: shapeTheme,
                        stateTheme: stateTheme,
                        color: .standard,
                        size: .extraSmall,
                        iconColor: colorTheme.onErrorContainer,
                        tapTargetSize: .shrinkWrap,
                      ),
                      tooltip: "Dismiss",
                      onPressed: () => store.dismissError(app.packageName),
                      icon: const Icon(MaterialSymbols.close_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (previousInstalled != null)
            buildSplitActions(
              secondaryLabel: "Open",
              onSecondaryPressed: () => store.openApp(app),
              primaryLabel: "Try again",
              onPrimaryPressed: () => store.install(app, build: targetBuild),
            )
          else
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: buttonStyle(
                  color: .tonal,
                  size: .medium,
                  containerColor: colorTheme.errorContainer,
                  contentColor: colorTheme.onErrorContainer,
                ),
                onPressed: () => store.install(app, build: targetBuild),
                child: const Text("Try again"),
              ),
            ),
        ],
      ),
    };
  }
}
