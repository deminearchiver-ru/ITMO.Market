import 'dart:async';

import 'package:app/data/data.dart';
import 'package:app/flutter.dart';
import 'package:http/http.dart' as http;

/// Resolves the backend base URI from the `API_BASE_URL` compile-time
/// environment variable, falling back to the local development host.
Uri resolveDefaultApiBaseUri() {
  const configured = String.fromEnvironment("API_BASE_URL");
  final trimmed = configured.trim();
  if (trimmed.isNotEmpty) {
    final uri = Uri.tryParse(trimmed);
    if (uri != null &&
        uri.hasScheme &&
        (uri.scheme == "http" || uri.scheme == "https") &&
        uri.host.isNotEmpty) {
      return uri;
    }
  }
  if (!kIsWeb && defaultTargetPlatform == .android) {
    return Uri.parse("http://10.0.2.2:8000");
  }
  return Uri.parse("http://127.0.0.1:8000");
}

/// Composes and owns the application's data-layer dependencies.
class VendingBootstrap {
  new({
    Uri? baseUri,
    http.Client? httpClient,
    PackageManagerRepository? packageManagerRepository,
    PackageInstallRepository? packageInstallRepository,
    ApkDownloadEngine Function(BuildRepository buildRepository)?
    downloadEngineBuilder,
  }) : apiClient = VendingApiClient(
         baseUri: baseUri ?? resolveDefaultApiBaseUri(),
         httpClient: httpClient,
       ),
       packageManagerRepository =
           packageManagerRepository ?? AndroidPackageManagerRepository() {
    appRepository = AppRepository(apiClient: apiClient);
    categoryRepository = CategoryRepository(apiClient: apiClient);
    buildRepository = BuildRepository(apiClient: apiClient);
    this.packageInstallRepository =
        packageInstallRepository ??
        AndroidPackageInstallRepository(
          buildRepository: buildRepository,
          packageManagerRepository: this.packageManagerRepository,
          downloadEngine: downloadEngineBuilder?.call(buildRepository),
        );
  }

  final VendingApiClient apiClient;
  late final AppRepository appRepository;
  late final CategoryRepository categoryRepository;
  late final BuildRepository buildRepository;
  final PackageManagerRepository packageManagerRepository;
  late final PackageInstallRepository packageInstallRepository;

  /// Initializes persistent background download tracking, notifications, and
  /// rehydrates tasks completed or active while the app was suspended.
  ///
  /// Should be awaited in `main()` right after
  /// `WidgetsFlutterBinding.ensureInitialized()` and before `runApp()`.
  Future<void> initialize() => packageInstallRepository.initialize();

  Future<void> dispose() async {
    apiClient.close();
    await packageInstallRepository.dispose();
  }
}
