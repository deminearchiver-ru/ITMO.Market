import 'package:flutter/foundation.dart';

/// Streaming APK download returned by `GET /api/v1/builds/{build_id}/download`.
///
/// Intentionally uses identity equality rather than value equality because it
/// wraps an active, single-subscription HTTP response byte stream.
@immutable
final class const BuildDownload({
  /// Stream of raw APK byte chunks.
  required final Stream<List<int>> bytes,

  /// Total size of the response body in bytes, or `null` when unknown.
  final int? contentLength,

  /// Value of the `Content-Type` response header, if present.
  final String? contentType,

  /// Parsed file name from the `Content-Disposition` header, if present.
  final String? fileName,
}) with Diagnosticable {
  this
    : assert(
        contentLength == null || contentLength >= 0,
        "contentLength must be non-negative",
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Stream<List<int>>>("bytes", bytes))
      ..add(IntProperty("contentLength", contentLength, defaultValue: null))
      ..add(StringProperty("contentType", contentType, defaultValue: null))
      ..add(StringProperty("fileName", fileName, defaultValue: null));
  }
}
