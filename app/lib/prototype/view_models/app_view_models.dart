import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/poc/poc.dart';

class const CategoryViewData({
  required final String id,
  required final String name,
  required final String slug,
  required final int appsCount,
}) {
  static CategoryViewData fromPoc(PrototypeCategory category) =>
      CategoryViewData(
        id: category.id,
        name: category.name,
        slug: category.slug,
        appsCount: category.appsCount,
      );

  static CategoryViewData fromBackend(AppCategory category) =>
      CategoryViewData(
        id: category.id,
        name: category.name,
        slug: category.slug,
        appsCount: category.appsCount,
      );
}

class const AppBuildViewData({
  required final String id,
  required final String versionName,
  required final int versionCode,
  required final String architecture,
  required final String fileName,
  required final int sizeInBytes,
  required final DateTime createdAt,
}) {
  static AppBuildViewData fromPoc(PrototypeAppBuild build) =>
      AppBuildViewData(
        id: build.id,
        versionName: build.versionName,
        versionCode: build.versionCode,
        architecture: build.architecture,
        fileName: build.fileName,
        sizeInBytes: build.sizeInBytes,
        createdAt: build.createdAt,
      );

  static AppBuildViewData fromBackend(AppBuild build) => AppBuildViewData(
    id: build.id,
    versionName: build.versionName,
    versionCode: build.versionCode,
    architecture: build.architecture,
    fileName: build.fileName,
    sizeInBytes: build.sizeInBytes,
    createdAt: build.createdAt,
  );
}

sealed class const AppIconSpec();

final class const PocAppIconSpec({
  required final bool hasIcon,
  required final Color color,
  required final IconData icon,
}) extends AppIconSpec;

final class const NetworkAppIconSpec({
  required final Uri uri,
  final bool hasIcon = true,
}) extends AppIconSpec;

sealed class const PrototypeScreenshot({required final int index});

final class const PocPrototypeScreenshot({
  required super.index,
  required final String appName,
  required final Color color,
  required final IconData icon,
}) extends PrototypeScreenshot;

final class const NetworkPrototypeScreenshot({
  required super.index,
  required final Uri uri,
}) extends PrototypeScreenshot;

class const AppViewData({
  required final String id,
  required final String name,
  required final String developer,
  required final String categoryName,
  required final String packageName,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  required final AppIconSpec icon,
}) {
  String get ageRatingLabel => "$ageRating+";

  static AppViewData fromPoc(PrototypeAppItem app) => AppViewData(
    id: app.id,
    name: app.name,
    developer: app.developer,
    categoryName: pocCategoryById(app.categoryId).name,
    packageName: app.packageName,
    shortDescription: app.shortDescription,
    fullDescription: app.fullDescription,
    ageRating: app.ageRating,
    icon: PocAppIconSpec(
      hasIcon: app.hasIcon,
      color: app.color,
      icon: app.icon,
    ),
  );

  static AppViewData fromBackend(
    AppInfo app, {
    required String categoryName,
    required Uri iconUri,
    bool hasIcon = true,
  }) => AppViewData(
    id: app.id,
    name: app.name,
    developer: app.developer,
    categoryName: categoryName,
    packageName: app.packageName,
    shortDescription: app.shortDescription,
    fullDescription: app.fullDescription,
    ageRating: app.ageRating,
    icon: NetworkAppIconSpec(uri: iconUri, hasIcon: hasIcon),
  );
}

sealed class const InstallViewState() {
  bool get isInProgress =>
      this is InstallViewPending ||
      this is InstallViewDownloading ||
      this is InstallViewInstalling ||
      this is InstallViewUninstalling;
}

final class const InstallViewNotInstalled() extends InstallViewState;

final class const InstallViewPending({
  final int? totalBytes,
  final bool isUpdate = false,
}) extends InstallViewState;

final class const InstallViewDownloading({
  final double? progress,
  final int? totalBytes,
  final bool isUpdate = false,
}) extends InstallViewState;

final class const InstallViewInstalling({final bool isUpdate = false})
    extends InstallViewState;

final class const InstallViewInstalled({
  final String? versionName,
  final bool hasUpdate = false,
  final String? updateVersionName,
}) extends InstallViewState;

final class const InstallViewUninstalling() extends InstallViewState;

final class const InstallViewFailed({
  required final String message,
  final bool hasPreviousInstalled = false,
}) extends InstallViewState;

class const InstallActions({
  required final VoidCallback? onInstall,
  required final VoidCallback onCancel,
  required final VoidCallback onOpen,
  required final VoidCallback onUninstall,
  required final VoidCallback onDismissError,
}) {
  static const empty = InstallActions(
    onInstall: null,
    onCancel: _noop,
    onOpen: _noop,
    onUninstall: _noop,
    onDismissError: _noop,
  );

  static void _noop() {}
}
