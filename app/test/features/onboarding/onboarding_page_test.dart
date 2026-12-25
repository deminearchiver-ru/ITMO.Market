import 'dart:convert';
import 'dart:math' as math;

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/apps/apps.dart';
import 'package:app/features/onboarding/onboarding.dart';
import 'package:app/flutter.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  statusCode,
  headers: const {"content-type": "application/json"},
);

const _app1 = AppInfo(
  id: "11111111-1111-4111-8111-111111111101",
  name: "AppOne",
  shortDescription: "Short 1",
  fullDescription: "Full 1",
  ageRating: 0,
  categoryId: "22222222-2222-4222-8222-222222222221",
  developer: "ITMO",
  packageName: "ru.itmo.appone",
);

const _app2 = AppInfo(
  id: "11111111-1111-4111-8111-111111111102",
  name: "AppTwo",
  shortDescription: "Short 2",
  fullDescription: "Full 2",
  ageRating: 0,
  categoryId: "22222222-2222-4222-8222-222222222221",
  developer: "ITMO",
  packageName: "ru.itmo.apptwo",
);

class _FakePackageManagerRepository implements PackageManagerRepository {
  new({this.isSupported = true, this.canInstall = false});

  @override
  final bool isSupported;

  bool canInstall;
  int openSettingsCalls = 0;

  @override
  List<String> get supportedArchitectures => const ["arm64-v8a"];

  @override
  bool canRequestPackageInstalls() => isSupported && canInstall;

  @override
  bool openInstallUnknownAppsSettings() {
    openSettingsCalls += 1;
    canInstall = true;
    return true;
  }

  @override
  String? getCacheDirectoryPath() => null;

  @override
  Uint8List? getApplicationIcon(
    String packageName, {
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => null;

  @override
  String? getApplicationLabel(String packageName) => null;

  @override
  InstallSourceInfo? getInstallSourceInfo(String packageName) => null;

  @override
  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags}) => const [];

  @override
  PackageInfo? getPackageInfo(String packageName, {PackageInfoFlags? flags}) =>
      null;

  @override
  bool isPackageInstalled(String packageName) => false;

  @override
  bool launchLeanback(String packageName) => false;

  @override
  bool openApp(String packageName) => false;
}

void main() {
  group("OnboardingBloc", () {
    blocTest<OnboardingBloc, OnboardingState>(
      "shuffles and duplicates app icon URIs to fill gridTileCount when fewer apps exist",
      build: () {
        final apiClient = VendingApiClient(
          baseUri: Uri.parse("https://itmo.market"),
          httpClient: MockClient(
            (request) async => _json({
              "items": [_app1.toJson(), _app2.toJson()],
              "total": 2,
              "limit": 50,
              "offset": 0,
              "end": true,
            }),
          ),
        );
        return OnboardingBloc(
          appRepository: AppRepository(apiClient: apiClient),
          packageManagerRepository: _FakePackageManagerRepository(
            isSupported: true,
            canInstall: false,
          ),
          gridTileCount: 20,
          random: math.Random(42),
        );
      },
      act: (bloc) => bloc.add(const OnboardingStarted()),
      verify: (bloc) {
        expect(bloc.state.iconsLoaded, isTrue);
        expect(bloc.state.iconUris, hasLength(20));
        expect(
          bloc.state.iconUris.toSet(),
          equals({
            Uri.parse("https://itmo.market/api/v1/apps/${_app1.id}/icon/"),
            Uri.parse("https://itmo.market/api/v1/apps/${_app2.id}/icon/"),
          }),
        );
        expect(bloc.state.hasInstallPermission, isFalse);
      },
    );
  });

  testWidgets(
    "VendingApp steps through 3-screen onboarding (Welcome -> Permissions -> Ready) into AppsPage",
    (tester) async {
      final fakePm = _FakePackageManagerRepository(
        isSupported: true,
        canInstall: false,
      );
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        packageManagerRepository: fakePm,
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json(const <Object>[]);
          }
          return _json({
            "items": [_app1.toJson()],
            "total": 1,
            "limit": 50,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(VendingApp(bootstrap: bootstrap));
      await tester.pumpAndSettle();

      // Step 1: Welcome
      expect(find.text("Добро пожаловать в ITMO.Market"), findsOneWidget);
      await tester.tap(find.byTooltip("Далее"));
      await tester.pumpAndSettle();

      // Step 2: Permissions
      expect(find.text("Установка неизвестных приложений"), findsOneWidget);
      expect(find.text("Уведомления о скачивании"), findsOneWidget);
      expect(find.text("Уведомления включены"), findsOneWidget);
      expect(find.text("Разрешить установку"), findsOneWidget);
      await tester.tap(find.text("Разрешить установку"));
      await tester.pumpAndSettle();
      expect(fakePm.openSettingsCalls, 1);
      expect(find.text("Разрешение предоставлено"), findsOneWidget);

      await tester.tap(find.text("Продолжить"));
      await tester.pumpAndSettle();

      // Step 3: Ready -> Go to Store
      expect(find.text("Всё готово"), findsOneWidget);
      await tester.tap(find.text("Перейти в каталог"));
      await tester.pumpAndSettle();

      expect(find.byType(AppsPage), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
      expect(bootstrap.settingsRepository.currentSettings.isFirstRun, isFalse);
    },
  );

  testWidgets(
    "VendingApp skips onboarding and launches directly into AppsPage when isFirstRun is false",
    (tester) async {
      final settingsRepo = InMemorySettingsRepository(
        initialSettings: const AppSettings(isFirstRun: false),
      );
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        settingsRepository: settingsRepo,
        httpClient: MockClient((request) async {
          if (request.url.path == "/api/v1/categories/") {
            return _json(const <Object>[]);
          }
          return _json({
            "items": [_app1.toJson()],
            "total": 1,
            "limit": 20,
            "offset": 0,
            "end": true,
          });
        }),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(VendingApp(bootstrap: bootstrap));
      await tester.pumpAndSettle();

      expect(find.byType(AppsPage), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
    },
  );

  testWidgets(
    "OnboardingPage only enables NavigatorPopHandler when nested steps can pop",
    (tester) async {
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        packageManagerRepository: _FakePackageManagerRepository(
          isSupported: false,
        ),
        httpClient: MockClient(
          (_) async => _json({
            "items": const <Object>[],
            "total": 0,
            "limit": 50,
            "offset": 0,
            "end": true,
          }),
        ),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(
        VendingApp(bootstrap: bootstrap, showOnboarding: true),
      );
      await tester.pumpAndSettle();

      final popHandlerFinder = find.byWidgetPredicate(
        (widget) => widget is NavigatorPopHandler,
      );

      // Step 1: nested navigator cannot pop -> system back must not be trapped.
      expect(
        tester.widget<NavigatorPopHandler>(popHandlerFinder).enabled,
        isFalse,
      );

      // Step 2: nested navigator can pop -> system back pops to Step 1.
      await tester.tap(find.byTooltip("Далее"));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigatorPopHandler>(popHandlerFinder).enabled,
        isTrue,
      );

      // Back to Step 1 -> disabled again.
      await tester.tap(find.byTooltip("Назад"));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigatorPopHandler>(popHandlerFinder).enabled,
        isFalse,
      );
    },
  );

  testWidgets(
    "VendingApp clears isFirstRun once onboarding is displayed so closing mid-flow does not repeat it",
    (tester) async {
      final settingsRepo = InMemorySettingsRepository(
        initialSettings: const AppSettings(isFirstRun: true),
      );
      final bootstrap = VendingBootstrap(
        baseUri: Uri.parse("https://itmo.market"),
        settingsRepository: settingsRepo,
        packageManagerRepository: _FakePackageManagerRepository(
          isSupported: false,
        ),
        httpClient: MockClient(
          (_) async => _json({
            "items": const <Object>[],
            "total": 0,
            "limit": 50,
            "offset": 0,
            "end": true,
          }),
        ),
      );
      addTearDown(bootstrap.dispose);

      await tester.pumpWidget(VendingApp(bootstrap: bootstrap));
      await tester.pumpAndSettle();

      // Still showing Welcome step on this launch, but first-run flag is
      // already cleared so reopening without tapping the final button enters
      // the store directly.
      expect(find.byType(OnboardingPage), findsOneWidget);
      expect(settingsRepo.currentSettings.isFirstRun, isFalse);
    },
  );
}
