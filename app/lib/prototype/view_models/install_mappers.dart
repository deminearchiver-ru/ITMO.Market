import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/config/backend_install_coordinator.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/view_models/app_view_models.dart';

InstallViewState mapPocInstallState(
  PrototypeAppItem app,
  InstallStore store, {
  PrototypeAppBuild? targetBuild,
}) {
  final status = store.statusOf(app.packageName);
  final effectiveBuild = targetBuild ?? recommendedBuildForApp(app.id);
  final hasUpdate = store.hasUpdateAvailable(app, build: effectiveBuild);
  return switch (status) {
    InstallNotInstalled() => const InstallViewNotInstalled(),
    InstallPending(:final build, :final previousInstalled) =>
      InstallViewPending(
        totalBytes: build.sizeInBytes,
        isUpdate: previousInstalled != null,
      ),
    InstallDownloading(
      :final build,
      :final progress,
      :final previousInstalled,
    ) =>
      InstallViewDownloading(
        progress: progress,
        totalBytes: build.sizeInBytes,
        isUpdate: previousInstalled != null,
      ),
    InstallInstalling(:final previousInstalled) => InstallViewInstalling(
      isUpdate: previousInstalled != null,
    ),
    InstallInstalled(:final versionName) => InstallViewInstalled(
      versionName: versionName,
      hasUpdate: hasUpdate,
      updateVersionName: hasUpdate ? effectiveBuild?.versionName : null,
    ),
    InstallUninstalling() => const InstallViewUninstalling(),
    InstallFailed(:final message, :final previousInstalled) =>
      InstallViewFailed(
        message: message,
        hasPreviousInstalled: previousInstalled != null,
      ),
  };
}

InstallActions mapPocInstallActions(
  PrototypeAppItem app,
  InstallStore store, {
  PrototypeAppBuild? targetBuild,
}) {
  final effectiveBuild = targetBuild ?? recommendedBuildForApp(app.id);
  return InstallActions(
    onInstall: effectiveBuild != null
        ? () => store.install(app, build: effectiveBuild)
        : null,
    onCancel: () => store.cancel(app.packageName),
    onOpen: () => store.openApp(app),
    onUninstall: () => store.uninstall(app.packageName),
    onDismissError: () => store.dismissError(app.packageName),
  );
}

InstallViewState mapBackendInstallState(
  AppInfo app,
  AppInstallStatus status,
  BackendInstallCoordinatorController coordinator, {
  AppBuild? targetBuild,
}) {
  final packageName = app.packageName;
  final effectiveBuild = targetBuild ?? coordinator.knownBuildOf(packageName);
  final previousInstalled = coordinator.previousInstalledOf(packageName);

  if (coordinator.isResolving(packageName) &&
      (status is AppNotInstalled || status is AppInstallFailed)) {
    return InstallViewPending(
      totalBytes: effectiveBuild?.sizeInBytes,
      isUpdate: previousInstalled != null,
    );
  }

  return switch (status) {
    AppNotInstalled() => const InstallViewNotInstalled(),
    AppDownloading(:final progress) => InstallViewDownloading(
      progress: progress,
      totalBytes: effectiveBuild?.sizeInBytes,
      isUpdate: previousInstalled != null,
    ),
    AppDownloaded() || AppInstalling() => InstallViewInstalling(
      isUpdate: previousInstalled != null,
    ),
    AppInstalled(:final installedVersionName, :final installedVersionCode) =>
      () {
        final hasUpdate =
            targetBuild != null &&
            installedVersionCode != null &&
            targetBuild.versionCode > installedVersionCode;
        return InstallViewInstalled(
          versionName: installedVersionName,
          hasUpdate: hasUpdate,
          updateVersionName: hasUpdate ? targetBuild.versionName : null,
        );
      }(),
    AppUninstalling() => const InstallViewUninstalling(),
    AppInstallFailed(:final message) => InstallViewFailed(
      message: message,
      hasPreviousInstalled: previousInstalled != null,
    ),
  };
}

InstallActions mapBackendInstallActions(
  AppInfo app,
  BackendInstallCoordinatorController coordinator, {
  AppBuild? targetBuild,
  bool allowInstallWithoutBuild = true,
}) => InstallActions(
  onInstall: targetBuild != null || allowInstallWithoutBuild
      ? () => coordinator.install(app, build: targetBuild)
      : null,
  onCancel: () => coordinator.cancel(app.packageName),
  onOpen: () => coordinator.open(app),
  onUninstall: () => coordinator.uninstall(app.packageName),
  onDismissError: () => coordinator.dismissError(app.packageName),
);

List<AppViewData> get skeletonAppPlaceholders => [
  for (final app in pocApps.take(6)) AppViewData.fromPoc(app),
];

List<CategoryViewData> get skeletonCategoryPlaceholders => [
  for (final category in pocCategories) CategoryViewData.fromPoc(category),
];
