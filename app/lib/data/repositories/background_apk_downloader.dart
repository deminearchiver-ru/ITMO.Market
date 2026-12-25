import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/repositories/build_repository.dart';
import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Request describing an APK build to enqueue for download.
final class const ApkDownloadRequest({
  required final String taskId,
  required final String packageName,
  required final String appId,
  required final String appName,
  required final String buildId,
  required final String versionName,
  required final int versionCode,
  required final Uri downloadUri,
  required final String fileName,
  required final int expectedSizeBytes,
});

/// Event emitted by an [ApkDownloadEngine] as a download progresses or finishes.
sealed class const ApkDownloadUpdate({
  required final String taskId,
  required final String packageName,
  required final String buildId,
});

/// Periodic download progress update (`progress` is in `0.0..1.0` or `null`
/// when indeterminate / queued / waiting to retry).
final class const ApkDownloadProgress({
  required super.taskId,
  required super.packageName,
  required super.buildId,
  required final double? progress,
}) extends ApkDownloadUpdate;

/// Download finished and the APK file is available on disk at [file].
final class const ApkDownloadCompleted({
  required super.taskId,
  required super.packageName,
  required super.buildId,
  required final File file,
  final int? versionCode,
}) extends ApkDownloadUpdate;

/// Download was canceled by the user or superseded by a newer request.
final class const ApkDownloadCanceled({
  required super.taskId,
  required super.packageName,
  required super.buildId,
}) extends ApkDownloadUpdate;

/// Download failed with a user-facing error [message].
final class const ApkDownloadFailed({
  required super.taskId,
  required super.packageName,
  required super.buildId,
  required final String message,
}) extends ApkDownloadUpdate;

/// Snapshot of a persisted download record rehydrated on app startup.
sealed class const ApkDownloadSnapshot({
  required final String taskId,
  required final String packageName,
  required final String buildId,
});

/// Persisted in-flight download that is still active in the native queue.
final class const ApkDownloadActiveSnapshot({
  required super.taskId,
  required super.packageName,
  required super.buildId,
  required final double? progress,
  final int? versionCode,
}) extends ApkDownloadSnapshot;

/// Persisted download that completed while the app was suspended or closed.
final class const ApkDownloadCompletedSnapshot({
  required super.taskId,
  required super.packageName,
  required super.buildId,
  required final File file,
  final int? versionCode,
}) extends ApkDownloadSnapshot;

/// Abstraction over the underlying APK download transport so production uses
/// `background_downloader` while host tests can inject deterministic fakes or
/// in-memory streams without platform channels.
abstract interface class ApkDownloadEngine {
  /// Broadcast stream of progress and terminal download updates.
  Stream<ApkDownloadUpdate> get updates;

  /// Initializes the engine, configures notifications/queues, registers native
  /// callbacks, and returns any persisted active or completed download records.
  Future<List<ApkDownloadSnapshot>> initialize();

  /// Enqueues [request] for download. Returns `true` if accepted by the engine.
  Future<bool> enqueue(ApkDownloadRequest request);

  /// Cancels an active download identified by [taskId].
  Future<void> cancel(String taskId);

  /// Removes any persistent tracking record for [taskId] (for example after an
  /// APK has been installed and its cached file deleted).
  Future<void> removeRecord(String taskId);

  /// Resolves the expected on-disk file for an APK identified by [fileName],
  /// returning `null` if unavailable.
  Future<File?> resolveApkFile(String fileName);

  /// Checks whether OS notification permission is currently granted.
  Future<bool> hasNotificationPermission();

  /// Requests OS notification permission and returns whether it is now granted.
  Future<bool> requestNotificationPermission();

  /// Detaches Dart listeners/callbacks without canceling active background OS
  /// downloads.
  Future<void> dispose();
}

/// Structured metadata stored in [DownloadTask.metaData] so background updates
/// and database rehydration work cleanly across cold restarts.
typedef ApkTaskMetadata = ({
  String packageName,
  String buildId,
  String? appId,
  String? appName,
  String? versionName,
  int? versionCode,
});

/// Production [ApkDownloadEngine] powered by `background_downloader`
/// (`FileDownloader`).
///
/// Follows `background_downloader` 9.x best practices:
/// - Isolated task group (`apkDownloadsGroup`) with `registerCallbacks` rather
///   than consuming the single-subscription global `updates` stream.
/// - Native persistent holding queue limiting concurrent APK downloads.
/// - Android 14+ User-Initiated Data Transfer (UIDT) via
///   `TransferHint.userInitiated` + `TransferHint.largeFile` paired with group
///   progress notifications (`progressBar: true`, `tapOpensFile: false`).
/// - Callbacks registered **before** `FileDownloader().start(autoCleanDatabase: true)`
///   so downloads that progressed or finished while suspended are never missed.
/// - Cold-start database rehydration from `FileDownloader().database`.
class BackgroundApkDownloader implements ApkDownloadEngine {
  new({
    FileDownloader? downloader,
    this.group = apkDownloadsGroup,
    this.downloadsSubdirectory = apkDownloadsDirectory,
    this.maxConcurrentDownloads = 3,
    this.maxConcurrentPerHost = 2,
    this.minimumAvailableSpaceMb = 50,
    this.foregroundFileSizeThresholdMb = 25,
    this.requestTimeout = const Duration(seconds: 30),
    this.stallTimeout = const Duration(seconds: 45),
    this.retries = 3,
  }) : _injectedDownloader = downloader;

  /// Dedicated task group isolating ITMO.Market APK downloads from other tasks.
  static const String apkDownloadsGroup = "itmo_market_apks";

  /// Subdirectory under [BaseDirectory.applicationSupport] where APKs are saved.
  static const String apkDownloadsDirectory = "apks";

  final FileDownloader? _injectedDownloader;
  final String group;
  final String downloadsSubdirectory;
  final int maxConcurrentDownloads;
  final int maxConcurrentPerHost;
  final int minimumAvailableSpaceMb;
  final int foregroundFileSizeThresholdMb;
  final Duration requestTimeout;
  final Duration stallTimeout;
  final int retries;

  final StreamController<ApkDownloadUpdate> _controller =
      StreamController<ApkDownloadUpdate>.broadcast();

  FileDownloader? _downloader;
  Future<List<ApkDownloadSnapshot>>? _initializeFuture;
  bool _callbacksRegistered = false;
  bool _disposed = false;

  FileDownloader get _client =>
      _downloader ??= _injectedDownloader ?? FileDownloader();

  @override
  Stream<ApkDownloadUpdate> get updates => _controller.stream;

  @override
  Future<List<ApkDownloadSnapshot>> initialize() {
    if (_disposed) return Future.value(const []);
    return _initializeFuture ??= _doInitialize();
  }

  Future<List<ApkDownloadSnapshot>> _doInitialize() async {
    try {
      final downloader = _client;

      await downloader.configure(
        globalConfig: [
          (Config.requestTimeout, requestTimeout),
          (
            Config.holdingQueue,
            (
              maxConcurrentDownloads,
              maxConcurrentPerHost,
              maxConcurrentDownloads,
            ),
          ),
        ],
        androidConfig: [
          (Config.checkAvailableSpace, minimumAvailableSpaceMb),
          (
            Config.runInForegroundIfFileLargerThan,
            foregroundFileSizeThresholdMb,
          ),
        ],
      );

      // Required for Android 14+ UIDT (`TransferHint.userInitiated`) and
      // foreground WorkManager fallback. `tapOpensFile` stays false because
      // installation is handled by our native AndroidPackageInstaller flow.
      // Register callbacks BEFORE calling `start()` so any background updates
      // delivered during startup reconciliation are captured immediately.
      downloader
        ..configureNotificationForGroup(
          group,
          running: const TaskNotification(
            "Скачивание {displayName}",
            "{progress} · {networkSpeed}",
          ),
          complete: const TaskNotification(
            "{displayName} скачано",
            "Готово к установке",
          ),
          error: const TaskNotification("Ошибка скачивания", "{displayName}"),
          paused: const TaskNotification(
            "Скачивание приостановлено",
            "{displayName}",
          ),
          progressBar: true,
          tapOpensFile: false,
        )
        ..registerCallbacks(
          group: group,
          taskStatusCallback: _onTaskStatusUpdate,
          taskProgressCallback: _onTaskProgressUpdate,
        );
      _callbacksRegistered = true;

      await downloader.start(
        autoCleanDatabase: true,
        doRescheduleKilledTasks: false,
      );

      return await _rehydrateRecords(downloader);
    } on MissingPluginException {
      // Host unit tests or unsupported platforms without native channels.
      return const [];
    } on UnimplementedError {
      return const [];
    }
  }

  Future<List<ApkDownloadSnapshot>> _rehydrateRecords(
    FileDownloader downloader,
  ) async {
    final records = await downloader.database.allRecords(group: group);
    final activeTaskIds = (await downloader.allTaskIds(group: group)).toSet();
    final snapshots = <ApkDownloadSnapshot>[];
    for (final record in records) {
      final meta = parseMetadata(record.task.metaData);
      if (meta == null) {
        await downloader.database.deleteRecordWithId(record.taskId);
        continue;
      }

      switch (record.status) {
        case .enqueued || .running || .waitingToRetry:
          if (activeTaskIds.contains(record.taskId)) {
            snapshots.add(
              ApkDownloadActiveSnapshot(
                taskId: record.taskId,
                packageName: meta.packageName,
                buildId: meta.buildId,
                progress: sanitizeProgress(record.progress),
                versionCode: meta.versionCode,
              ),
            );
          } else {
            // Prune stale DB rows whose native OS transfer is no longer alive.
            await downloader.database.deleteRecordWithId(record.taskId);
          }
        case .paused:
          // The app has no manual pause/resume UI, so attempt to resume a
          // paused OS task or prune it if it can no longer resume.
          final resumed = await downloader.resume(record.task);
          if (resumed) {
            snapshots.add(
              ApkDownloadActiveSnapshot(
                taskId: record.taskId,
                packageName: meta.packageName,
                buildId: meta.buildId,
                progress: sanitizeProgress(record.progress),
                versionCode: meta.versionCode,
              ),
            );
          } else {
            await downloader.database.deleteRecordWithId(record.taskId);
          }
        case .complete:
          final filePath = await record.task.filePath();
          final file = File(filePath);
          if (file.existsSync() && file.lengthSync() > 0) {
            snapshots.add(
              ApkDownloadCompletedSnapshot(
                taskId: record.taskId,
                packageName: meta.packageName,
                buildId: meta.buildId,
                file: file,
                versionCode: meta.versionCode,
              ),
            );
          } else {
            await downloader.database.deleteRecordWithId(record.taskId);
          }
        case .failed || .canceled || .notFound:
          await downloader.database.deleteRecordWithId(record.taskId);
      }
    }
    return List.unmodifiable(snapshots);
  }

  /// Builds the configured [DownloadTask] for an [ApkDownloadRequest].
  @visibleForTesting
  DownloadTask buildDownloadTask(ApkDownloadRequest request) => DownloadTask(
    taskId: request.taskId,
    url: request.downloadUri.toString(),
    filename: request.fileName,
    directory: downloadsSubdirectory,
    baseDirectory: .applicationSupport,
    group: group,
    updates: .statusAndProgress,
    retries: retries,
    allowPause: true,
    displayName: request.appName,
    metaData: encodeMetadata(
      packageName: request.packageName,
      buildId: request.buildId,
      appId: request.appId,
      appName: request.appName,
      versionName: request.versionName,
      versionCode: request.versionCode,
    ),
    transferHints: const {TransferHint.userInitiated, TransferHint.largeFile},
    stallTimeout: stallTimeout,
  );

  @override
  Future<bool> enqueue(ApkDownloadRequest request) async {
    if (_disposed) return false;
    await initialize();
    if (_disposed) return false;

    final task = buildDownloadTask(request);
    try {
      return await _client.enqueue(task);
    } on MissingPluginException {
      return false;
    } on UnimplementedError {
      return false;
    }
  }

  @override
  Future<void> cancel(String taskId) async {
    if (_disposed) return;
    try {
      await _client.cancelTaskWithId(taskId);
      await _client.database.deleteRecordWithId(taskId);
    } on MissingPluginException {
      // Ignore on unsupported host environments.
    } on UnimplementedError {
      // Ignore on unsupported host environments.
    }
  }

  @override
  Future<void> removeRecord(String taskId) async {
    if (_disposed) return;
    try {
      await _client.database.deleteRecordWithId(taskId);
    } on MissingPluginException {
      // Ignore on unsupported host environments.
    } on UnimplementedError {
      // Ignore on unsupported host environments.
    }
  }

  @override
  Future<File?> resolveApkFile(String fileName) async {
    try {
      final probe = DownloadTask(
        url: "https://localhost/",
        filename: fileName,
        directory: downloadsSubdirectory,
        baseDirectory: .applicationSupport,
        group: group,
      );
      final path = await probe.filePath();
      return File(path);
    } on MissingPluginException {
      return null;
    } on UnimplementedError {
      return null;
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> hasNotificationPermission() async {
    if (kIsWeb || defaultTargetPlatform != .android) return true;
    try {
      final status = await _client.permissions.status(.notifications);
      return status == .granted;
    } on MissingPluginException {
      return true;
    } on UnimplementedError {
      return true;
    }
  }

  @override
  Future<bool> requestNotificationPermission() async {
    if (kIsWeb || defaultTargetPlatform != .android) return true;
    try {
      final current = await _client.permissions.status(.notifications);
      if (current == .granted) return true;
      final requested = await _client.permissions.request(.notifications);
      return requested == .granted;
    } on MissingPluginException {
      return true;
    } on UnimplementedError {
      return true;
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_callbacksRegistered) {
      _callbacksRegistered = false;
      try {
        _client.unregisterCallbacks(group: group);
      } on Object {
        // Ignore teardown errors when platform bindings are gone.
      }
    }
    await _controller.close();
  }

  void _onTaskProgressUpdate(TaskProgressUpdate update) {
    if (_disposed) return;
    final meta = parseMetadata(update.task.metaData);
    if (meta == null) return;

    // Ignore negative sentinel progress values (-1.0 failed, -2.0 canceled,
    // -3.0 notFound, -4.0 waitingToRetry, -5.0 paused) because status updates
    // carry those transitions explicitly.
    final progress = sanitizeProgress(update.progress);
    if (progress == null) return;

    _controller.add(
      ApkDownloadProgress(
        taskId: update.task.taskId,
        packageName: meta.packageName,
        buildId: meta.buildId,
        progress: progress,
      ),
    );
  }

  void _onTaskStatusUpdate(TaskStatusUpdate update) {
    if (_disposed) return;
    final meta = parseMetadata(update.task.metaData);
    if (meta == null) return;

    switch (update.status) {
      case .enqueued || .running || .waitingToRetry || .paused:
        _controller.add(
          ApkDownloadProgress(
            taskId: update.task.taskId,
            packageName: meta.packageName,
            buildId: meta.buildId,
            progress: null,
          ),
        );
      case .complete:
        unawaited(_emitCompleted(update.task, meta));
      case .canceled:
        _controller.add(
          ApkDownloadCanceled(
            taskId: update.task.taskId,
            packageName: meta.packageName,
            buildId: meta.buildId,
          ),
        );
      case .notFound:
        _controller.add(
          ApkDownloadFailed(
            taskId: update.task.taskId,
            packageName: meta.packageName,
            buildId: meta.buildId,
            message: "APK-сборка не найдена на сервере (HTTP 404).",
          ),
        );
      case .failed:
        _controller.add(
          ApkDownloadFailed(
            taskId: update.task.taskId,
            packageName: meta.packageName,
            buildId: meta.buildId,
            message: describeTaskException(
              update.exception,
              responseStatusCode: update.responseStatusCode,
            ),
          ),
        );
    }
  }

  Future<void> _emitCompleted(Task task, ApkTaskMetadata meta) async {
    try {
      final path = await task.filePath();
      if (_disposed) return;
      final file = File(path);
      if (!file.existsSync()) {
        _controller.add(
          ApkDownloadFailed(
            taskId: task.taskId,
            packageName: meta.packageName,
            buildId: meta.buildId,
            message: "Не удалось найти скачанный APK-файл на устройстве.",
          ),
        );
        return;
      }
      _controller.add(
        ApkDownloadCompleted(
          taskId: task.taskId,
          packageName: meta.packageName,
          buildId: meta.buildId,
          file: file,
          versionCode: meta.versionCode,
        ),
      );
    } on Object catch (error) {
      if (_disposed) return;
      _controller.add(
        ApkDownloadFailed(
          taskId: task.taskId,
          packageName: meta.packageName,
          buildId: meta.buildId,
          message: "Не удалось получить доступ к скачанному APK-файлу: $error",
        ),
      );
    }
  }

  /// Converts a raw `background_downloader` progress value into a valid
  /// `0.0..1.0` double, returning `null` for negative sentinel values or NaN.
  static double? sanitizeProgress(double rawProgress) {
    if (rawProgress.isNaN || rawProgress.isInfinite || rawProgress < 0.0) {
      return null;
    }
    return rawProgress.clamp(0.0, 1.0);
  }

  /// Encodes package/build identity into a compact JSON string for
  /// [DownloadTask.metaData].
  static String encodeMetadata({
    required String packageName,
    required String buildId,
    String? appId,
    String? appName,
    String? versionName,
    int? versionCode,
  }) => jsonEncode({
    "packageName": packageName,
    "buildId": buildId,
    "appId": ?appId,
    "appName": ?appName,
    "versionName": ?versionName,
    "versionCode": ?versionCode,
  });

  /// Decodes [ApkTaskMetadata] from [DownloadTask.metaData], returning `null`
  /// if the payload is empty or malformed.
  static ApkTaskMetadata? parseMetadata(String raw) {
    if (raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return null;
      final packageName = decoded["packageName"];
      final buildId = decoded["buildId"];
      if (packageName is! String ||
          packageName.isEmpty ||
          buildId is! String ||
          buildId.isEmpty) {
        return null;
      }
      return (
        packageName: packageName,
        buildId: buildId,
        appId: decoded["appId"] as String?,
        appName: decoded["appName"] as String?,
        versionName: decoded["versionName"] as String?,
        versionCode: (decoded["versionCode"] as num?)?.toInt(),
      );
    } on FormatException {
      return null;
    }
  }

  /// Maps a [TaskException] or HTTP status code to a concise user-facing error.
  static String describeTaskException(
    TaskException? exception, {
    int? responseStatusCode,
  }) => switch (exception) {
    final TaskHttpException e =>
      e.httpResponseCode > 0
          ? "Ошибка сервера (HTTP ${e.httpResponseCode}) при скачивании."
          : (e.description.isNotEmpty
                ? e.description
                : "Ошибка HTTP при скачивании."),
    final TaskConnectionException e =>
      e.description.isNotEmpty
          ? "Ошибка соединения: ${e.description}"
          : "Ошибка сетевого подключения при скачивании.",
    final TaskFileSystemException e =>
      e.description.isNotEmpty
          ? "Ошибка хранилища: ${e.description}"
          : "Недостаточно памяти или не удалось сохранить APK-файл.",
    final TaskResumeException _ =>
      "Не удалось возобновить скачивание. Попробуйте снова.",
    final TaskUrlException _ => "Некорректная ссылка для скачивания APK.",
    final TaskException e when e.description.isNotEmpty => e.description,
    _ =>
      responseStatusCode != null && responseStatusCode >= 400
          ? "Ошибка скачивания (HTTP $responseStatusCode)."
          : "Не удалось скачать файл. Попробуйте снова.",
  };
}

/// Lightweight in-process HTTP streaming [ApkDownloadEngine] backed by
/// [BuildRepository.downloadBuild].
///
/// Useful for host Dart unit tests where `MockClient.streaming` simulates APK
/// byte streams without requiring native `background_downloader` channels.
class StreamingApkDownloader implements ApkDownloadEngine {
  new({
    required this._buildRepository,
    required this._downloadsDirectoryProvider,
    this._progressThrottleInterval = const Duration(milliseconds: 100),
    this._clock = DateTime.now,
  });

  final BuildRepository _buildRepository;
  final FutureOr<Directory> Function() _downloadsDirectoryProvider;
  final Duration _progressThrottleInterval;
  final DateTime Function() _clock;

  final StreamController<ApkDownloadUpdate> _controller =
      StreamController<ApkDownloadUpdate>.broadcast();
  final Map<String, _StreamingTask> _activeTasks = {};
  Directory? _cachedDirectory;
  bool _disposed = false;

  @override
  Stream<ApkDownloadUpdate> get updates => _controller.stream;

  @override
  Future<List<ApkDownloadSnapshot>> initialize() async => const [];

  @override
  Future<bool> enqueue(ApkDownloadRequest request) async {
    if (_disposed) return false;
    await _abortTask(request.taskId);
    if (_disposed) return false;

    final task = _StreamingTask(request);
    _activeTasks[request.taskId] = task;
    _controller.add(
      ApkDownloadProgress(
        taskId: request.taskId,
        packageName: request.packageName,
        buildId: request.buildId,
        progress: 0.0,
      ),
    );
    unawaited(_run(task));
    return true;
  }

  @override
  Future<void> cancel(String taskId) async {
    final active = _activeTasks[taskId];
    await _abortTask(taskId);
    if (active != null && !_disposed) {
      _controller.add(
        ApkDownloadCanceled(
          taskId: taskId,
          packageName: active.request.packageName,
          buildId: active.request.buildId,
        ),
      );
    }
  }

  @override
  Future<void> removeRecord(String taskId) async {}

  @override
  Future<File?> resolveApkFile(String fileName) async {
    final dir = await _resolveDirectory();
    return File("${dir.path}/$fileName");
  }

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final taskId in _activeTasks.keys.toList(growable: false)) {
      await _abortTask(taskId);
    }
    await _controller.close();
  }

  Future<Directory> _resolveDirectory() async {
    if (_cachedDirectory case final cached?) return cached;
    final dir = await _downloadsDirectoryProvider();
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return _cachedDirectory = dir;
  }

  bool _isStale(_StreamingTask task) =>
      _disposed || task.cancelled || _activeTasks[task.request.taskId] != task;

  Future<void> _run(_StreamingTask task) async {
    final request = task.request;
    IOSink? sink;
    File? partFile;
    StreamSubscription<List<int>>? subscription;
    var completed = false;
    try {
      final dir = await _resolveDirectory();
      if (_isStale(task)) return;

      final targetFile = File("${dir.path}/${request.fileName}");
      partFile = File("${targetFile.path}.part");
      await _deleteQuietly(partFile);
      if (_isStale(task)) return;

      final buildDownload = await _buildRepository.downloadBuild(
        request.buildId,
      );
      if (_isStale(task)) {
        await buildDownload.bytes.listen((_) {}).cancel();
        return;
      }

      sink = partFile.openWrite();

      final totalBytes =
          buildDownload.contentLength ??
          (request.expectedSizeBytes > 0 ? request.expectedSizeBytes : null);
      var receivedBytes = 0;
      double? lastEmittedProgress = 0.0;
      var lastEmitTime = _clock();

      final completer = Completer<void>();
      task.completion = completer;
      subscription = buildDownload.bytes.listen(
        (chunk) {
          if (task.cancelled || _disposed) return;
          sink?.add(chunk);
          receivedBytes += chunk.length;

          final progress = totalBytes != null && totalBytes > 0
              ? (receivedBytes / totalBytes).clamp(0.0, 1.0)
              : null;
          final now = _clock();
          final shouldEmit = progress == null
              ? lastEmittedProgress != null
              : lastEmittedProgress == null ||
                    (progress - lastEmittedProgress!).abs() >= 0.01 ||
                    now.difference(lastEmitTime) >= _progressThrottleInterval;
          if (shouldEmit) {
            lastEmittedProgress = progress;
            lastEmitTime = now;
            _controller.add(
              ApkDownloadProgress(
                taskId: request.taskId,
                packageName: request.packageName,
                buildId: request.buildId,
                progress: progress,
              ),
            );
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        cancelOnError: true,
      );
      task.subscription = subscription;

      if (_isStale(task)) return;

      await completer.future;
      if (_isStale(task)) return;

      await sink.flush();
      await sink.close();
      sink = null;

      if (_isStale(task)) return;

      await _deleteQuietly(targetFile);
      final finalFile = await partFile.rename(targetFile.path);
      partFile = null;
      completed = true;

      if (_isStale(task)) {
        await _deleteQuietly(finalFile);
        return;
      }

      _activeTasks.remove(request.taskId);
      _controller.add(
        ApkDownloadCompleted(
          taskId: request.taskId,
          packageName: request.packageName,
          buildId: request.buildId,
          file: finalFile,
          versionCode: request.versionCode,
        ),
      );
    } on Object catch (error) {
      if (_isStale(task)) return;
      _activeTasks.remove(request.taskId);
      final message = switch (error) {
        final VendingException e => e.message,
        final FileSystemException e =>
          "Не удалось сохранить APK-файл: ${e.osError?.message ?? e.message}",
        _ => "Ошибка скачивания: $error",
      };
      _controller.add(
        ApkDownloadFailed(
          taskId: request.taskId,
          packageName: request.packageName,
          buildId: request.buildId,
          message: message,
        ),
      );
    } finally {
      task
        ..subscription = null
        ..completion = null;
      if (subscription != null) {
        try {
          await subscription.cancel();
        } on Object {
          // Ignore cleanup errors.
        }
      }
      if (sink != null) {
        try {
          await sink.close();
        } on Object {
          // Ignore cleanup errors.
        }
      }
      // Guarantee `.part` is deleted ONLY after `sink.close()` completes so an
      // in-flight open/flush can never recreate or lock the file after deletion.
      if (!completed && partFile != null) {
        await _deleteQuietly(partFile);
      }
      if (!task.finished.isCompleted) {
        task.finished.complete();
      }
    }
  }

  Future<void> _abortTask(String taskId) async {
    final active = _activeTasks.remove(taskId);
    if (active == null) return;
    active.cancelled = true;
    final subscription = active.subscription;
    active.subscription = null;
    if (subscription != null) {
      try {
        await subscription.cancel();
      } on Object {
        // Ignore cleanup errors.
      }
    }
    final completion = active.completion;
    if (completion != null && !completion.isCompleted) {
      completion.complete();
    }
    // Wait until `_run`'s `finally` block has closed the IOSink and removed the
    // `.part` file from disk.
    await active.finished.future;
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (file.existsSync()) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore cleanup errors.
    }
  }
}

final class _StreamingTask {
  new(this.request);

  final ApkDownloadRequest request;
  final Completer<void> finished = Completer<void>();
  bool cancelled = false;
  StreamSubscription<List<int>>? subscription;
  Completer<void>? completion;
}
