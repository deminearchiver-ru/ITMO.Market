import 'dart:async';

import 'package:app/data/data.dart';
import 'package:http/http.dart' as http;

/// Default backend server URL used when `API_BASE_URL` is not provided via
/// `--dart-define`.
const String defaultApiBaseUrl = "http://45.88.177.236:8000";

/// Resolves the backend base URI from the `API_BASE_URL` compile-time
/// environment variable, falling back to [defaultApiBaseUrl].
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
  return Uri.parse(defaultApiBaseUrl);
}

/// Composes and owns the application's data-layer dependencies.
class VendingBootstrap {
  new({
    Uri? baseUri,
    http.Client? httpClient,
    SettingsRepository? settingsRepository,
    PackageManagerRepository? packageManagerRepository,
    PackageInstallRepository? packageInstallRepository,
    ApkDownloadEngine Function(BuildRepository buildRepository)?
    downloadEngineBuilder,
  }) : defaultApiBaseUri = baseUri ?? resolveDefaultApiBaseUri(),
       settingsRepository =
           settingsRepository ?? SharedPreferencesSettingsRepository(),
       packageManagerRepository =
           packageManagerRepository ?? AndroidPackageManagerRepository() {
    apiClient = VendingApiClient(
      baseUri: this.settingsRepository.currentSettings
          .resolveEffectiveServerUri(defaultApiBaseUri),
      httpClient: httpClient,
    );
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
    _settingsSubscription = this.settingsRepository.watchSettings().listen(
      _syncApiBaseUri,
    );
  }

  /// Default backend server [Uri] before any persisted debug override is
  /// applied.
  final Uri defaultApiBaseUri;
  final SettingsRepository settingsRepository;
  late final VendingApiClient apiClient;
  late final AppRepository appRepository;
  late final CategoryRepository categoryRepository;
  late final BuildRepository buildRepository;
  final PackageManagerRepository packageManagerRepository;
  late final PackageInstallRepository packageInstallRepository;
  late final StreamSubscription<AppSettings> _settingsSubscription;

  /// Loads persisted settings, applies any active debug server URL override,
  /// and initializes persistent background download tracking and rehydration.
  ///
  /// Should be awaited in `main()` right after
  /// `WidgetsFlutterBinding.ensureInitialized()` and before `runApp()`.
  Future<void> initialize() async {
    await settingsRepository.initialize();
    _syncApiBaseUri(settingsRepository.currentSettings);
    await packageInstallRepository.initialize();
  }

  void _syncApiBaseUri(AppSettings settings) {
    final previous = apiClient.baseUri;
    final target = settings.resolveEffectiveServerUri(defaultApiBaseUri);
    apiClient.setBaseUri(target);
    if (apiClient.baseUri != previous) {
      categoryRepository.invalidateCache();
    }
  }

  Future<void> dispose() async {
    await _settingsSubscription.cancel();
    apiClient.close();
    await packageInstallRepository.dispose();
    await settingsRepository.dispose();
  }
}
