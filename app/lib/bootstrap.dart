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
    PackageInstallRepository? packageInstallRepository,
  }) : apiClient = VendingApiClient(
         baseUri: baseUri ?? resolveDefaultApiBaseUri(),
         httpClient: httpClient,
       ),
       packageInstallRepository =
           packageInstallRepository ?? MockPackageInstallRepository() {
    appRepository = AppRepository(apiClient: apiClient);
    categoryRepository = CategoryRepository(apiClient: apiClient);
    buildRepository = BuildRepository(apiClient: apiClient);
  }

  final VendingApiClient apiClient;
  late final AppRepository appRepository;
  late final CategoryRepository categoryRepository;
  late final BuildRepository buildRepository;
  final PackageInstallRepository packageInstallRepository;

  Future<void> dispose() async {
    apiClient.close();
    await packageInstallRepository.dispose();
  }
}
