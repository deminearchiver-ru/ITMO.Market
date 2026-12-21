import 'package:app/models/models.dart';
import 'package:app/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const app = AppInfo(
    id: "11111111-1111-4111-8111-111111111111",
    name: "SuperCalc",
    descriptionShort: "Short",
    descriptionFull: "Full",
    ageRating: 0,
    categoryId: "22222222-2222-4222-8222-222222222222",
    developer: "ITMO",
    packageName: "ru.itmo.supercalc",
  );

  final build = AppBuild(
    id: "33333333-3333-4333-8333-333333333333",
    appId: app.id,
    versionName: "2.0.0",
    versionCode: 2,
    architecture: "arm64-v8a",
    filename: "2.0.0-arm64-v8a.apk",
    size: 4096,
    createdAt: DateTime.utc(2026, 12, 17, 12),
  );

  group("MockPackageInstallRepository", () {
    test(
      "simulates download -> downloaded -> install -> open -> uninstall",
      () async {
        final repo = MockPackageInstallRepository(
          downloadStepDuration: const Duration(milliseconds: 10),
          downloadSteps: 2,
          installDuration: const Duration(milliseconds: 10),
          uninstallDuration: const Duration(milliseconds: 10),
        );
        addTearDown(repo.dispose);

        expect(repo.statusOf(app.packageName), const AppNotInstalled());
        expect(await repo.openApp(packageName: app.packageName), isFalse);

        final emitted = <AppInstallStatus>[];
        final sub = repo.watchStatuses().listen(
          (map) => emitted.add(map[app.packageName] ?? const .notInstalled()),
        );
        addTearDown(sub.cancel);

        await repo.startDownload(app: app, build: build);
        await Future<void>.delayed(const Duration(milliseconds: 60));

        expect(
          repo.statusOf(app.packageName),
          AppDownloaded(
            buildId: build.id,
            apkUri: Uri.file("/mock/downloads/${build.filename}"),
          ),
        );
        expect(
          emitted,
          containsAllInOrder([
            AppDownloading(buildId: build.id, progress: 0.0),
            AppDownloading(buildId: build.id, progress: 0.5),
            AppDownloaded(
              buildId: build.id,
              apkUri: Uri.file("/mock/downloads/${build.filename}"),
            ),
          ]),
        );

        await repo.install(app: app, build: build);
        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(
          repo.statusOf(app.packageName),
          const AppInstalled(
            installedVersionName: "2.0.0",
            installedVersionCode: 2,
          ),
        );
        expect(await repo.openApp(packageName: app.packageName), isTrue);

        await repo.uninstall(packageName: app.packageName);
        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(repo.statusOf(app.packageName), const AppNotInstalled());
        expect(await repo.openApp(packageName: app.packageName), isFalse);
      },
    );

    test("cancels an in-progress download cleanly", () async {
      final repo = MockPackageInstallRepository(
        downloadStepDuration: const Duration(milliseconds: 30),
        downloadSteps: 3,
      );
      addTearDown(repo.dispose);

      await repo.startDownload(app: app, build: build);
      expect(repo.statusOf(app.packageName), isA<AppDownloading>());

      await repo.cancelDownload(packageName: app.packageName);
      expect(repo.statusOf(app.packageName), const AppNotInstalled());

      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(repo.statusOf(app.packageName), const AppNotInstalled());
    });
  });
}
