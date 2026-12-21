/// Streaming APK download returned by `GET /api/v1/builds/{build_id}/download`.
class const BuildDownload({
  required final Stream<List<int>> bytes,
  final int? contentLength,
  final String? contentType,
  final String? filename,
});
