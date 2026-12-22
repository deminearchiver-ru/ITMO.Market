import 'package:app/flutter.dart';

enum PrototypeDataSource { poc, backend }

const _defaultDataSource = bool.fromEnvironment("USE_BACKEND")
    ? PrototypeDataSource.backend
    : PrototypeDataSource.poc;

Uri? tryParseBackendBaseUri(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      !uri.hasScheme ||
      (uri.scheme != "http" && uri.scheme != "https") ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}

Uri _resolveDefaultBackendBaseUri() {
  const configured = String.fromEnvironment("API_BASE_URL");
  if (tryParseBackendBaseUri(configured) case final uri?) {
    return uri;
  }
  if (!kIsWeb && defaultTargetPlatform == .android) {
    return Uri.parse("http://10.0.2.2:8000");
  }
  return Uri.parse("http://127.0.0.1:8000");
}

String formatDisplayUri(Uri uri) {
  final text = uri.toString();
  return text.endsWith("/") && uri.path == "/"
      ? text.substring(0, text.length - 1)
      : text;
}

class PrototypeConfigController extends ChangeNotifier {
  new({PrototypeDataSource? initialDataSource, Uri? initialBackendBaseUri})
    : _dataSource = initialDataSource ?? _defaultDataSource,
      _backendBaseUri =
          initialBackendBaseUri ?? _resolveDefaultBackendBaseUri();

  PrototypeDataSource _dataSource;
  Uri _backendBaseUri;
  bool _enteredStore = false;

  PrototypeDataSource get dataSource => _dataSource;
  Uri get backendBaseUri => _backendBaseUri;
  bool get enteredStore => _enteredStore;
  bool get isBackend => _dataSource == .backend;

  void setDataSource(PrototypeDataSource next) {
    if (_dataSource == next) return;
    _dataSource = next;
    notifyListeners();
  }

  void toggleDataSource() => setDataSource(isBackend ? .poc : .backend);

  void setBackendBaseUri(Uri next) {
    if (_backendBaseUri == next) return;
    _backendBaseUri = next;
    notifyListeners();
  }

  void markEnteredStore() {
    _enteredStore = true;
  }
}

class PrototypeConfigScope
    extends InheritedNotifier<PrototypeConfigController> {
  const new({super.key, required super.notifier, required super.child});

  static PrototypeConfigController of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<PrototypeConfigScope>()!
      .notifier!;

  static PrototypeConfigController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PrototypeConfigScope>()!.notifier!;
}
