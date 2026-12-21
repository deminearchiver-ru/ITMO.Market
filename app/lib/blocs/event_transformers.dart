import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Processes only one event at a time, dropping any new events received while
/// the current event is still being handled.
///
/// Useful for pagination triggers (such as infinite scroll load-more) to avoid
/// firing duplicate requests.
EventTransformer<E> droppable<E>() => _droppableStream;

/// Processes only the latest event, cancelling any in-flight event handler when
/// a newer event arrives.
///
/// Useful for pull-to-refresh, category switching, and screen reloads where
/// stale responses must never overwrite newer ones.
EventTransformer<E> restartable<E>() => _restartableStream;

/// Debounces incoming events by [duration] and cancels any pending timer or
/// in-flight handler whenever a newer event arrives.
///
/// When [shouldSkipDebounce] returns `true` for an event (for example clearing
/// or explicitly submitting a search), any pending debounce timer or in-flight
/// handler is cancelled and the event is processed immediately.
EventTransformer<E> debounceRestartable<E>(
  Duration duration, {
  bool Function(E event)? shouldSkipDebounce,
}) => (events, mapper) {
  if (duration <= Duration.zero) {
    return _restartableStream(events, mapper);
  }
  return _debounceRestartableStream(
    events,
    mapper,
    duration: duration,
    shouldSkipDebounce: shouldSkipDebounce,
  );
};

Stream<E> _droppableStream<E>(Stream<E> events, EventMapper<E> mapper) {
  late final StreamController<E> controller;
  StreamSubscription<E>? outerSub;
  StreamSubscription<E>? innerSub;
  var outerDone = false;

  void closeIfDone() {
    if (outerDone && innerSub == null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  controller = StreamController<E>(
    sync: true,
    onListen: () {
      outerSub = events.listen(
        (event) {
          if (innerSub != null) return;
          late final StreamSubscription<E> sub;
          sub = mapper(event).listen(
            controller.add,
            onError: controller.addError,
            onDone: () {
              if (identical(innerSub, sub)) {
                innerSub = null;
              }
              closeIfDone();
            },
          );
          innerSub = sub;
        },
        onError: controller.addError,
        onDone: () {
          outerDone = true;
          closeIfDone();
        },
      );
    },
    onCancel: () async {
      final futures = <Future<void>>[
        if (innerSub case final sub?) sub.cancel(),
        if (outerSub case final sub?) sub.cancel(),
      ];
      innerSub = null;
      outerSub = null;
      await Future.wait(futures);
    },
  );

  return controller.stream;
}

Stream<E> _restartableStream<E>(Stream<E> events, EventMapper<E> mapper) {
  late final StreamController<E> controller;
  StreamSubscription<E>? outerSub;
  StreamSubscription<E>? innerSub;
  var outerDone = false;
  var generation = 0;

  void closeIfDone() {
    if (outerDone && innerSub == null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  controller = StreamController<E>(
    sync: true,
    onListen: () {
      outerSub = events.listen(
        (event) {
          generation += 1;
          final currentGen = generation;
          final previous = innerSub;
          innerSub = null;
          if (previous != null) {
            unawaited(previous.cancel());
          }

          late final StreamSubscription<E> sub;
          sub = mapper(event).listen(
            (data) {
              if (currentGen == generation && !controller.isClosed) {
                controller.add(data);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (currentGen == generation && !controller.isClosed) {
                controller.addError(error, stackTrace);
              }
            },
            onDone: () {
              if (currentGen == generation) {
                innerSub = null;
                closeIfDone();
              }
            },
          );
          innerSub = sub;
        },
        onError: controller.addError,
        onDone: () {
          outerDone = true;
          closeIfDone();
        },
      );
    },
    onCancel: () async {
      generation += 1;
      final futures = <Future<void>>[
        if (innerSub case final sub?) sub.cancel(),
        if (outerSub case final sub?) sub.cancel(),
      ];
      innerSub = null;
      outerSub = null;
      await Future.wait(futures);
    },
  );

  return controller.stream;
}

Stream<E> _debounceRestartableStream<E>(
  Stream<E> events,
  EventMapper<E> mapper, {
  required Duration duration,
  bool Function(E event)? shouldSkipDebounce,
}) {
  late final StreamController<E> controller;
  StreamSubscription<E>? outerSub;
  StreamSubscription<E>? innerSub;
  Timer? debounceTimer;
  var outerDone = false;
  var generation = 0;

  void closeIfDone() {
    if (outerDone &&
        debounceTimer == null &&
        innerSub == null &&
        !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  void startEvent(E event, int currentGen) {
    late final StreamSubscription<E> sub;
    sub = mapper(event).listen(
      (data) {
        if (currentGen == generation && !controller.isClosed) {
          controller.add(data);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (currentGen == generation && !controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      },
      onDone: () {
        if (currentGen == generation) {
          innerSub = null;
          closeIfDone();
        }
      },
    );
    innerSub = sub;
  }

  controller = StreamController<E>(
    sync: true,
    onListen: () {
      outerSub = events.listen(
        (event) {
          generation += 1;
          final currentGen = generation;
          debounceTimer?.cancel();
          debounceTimer = null;
          final previous = innerSub;
          innerSub = null;
          if (previous != null) {
            unawaited(previous.cancel());
          }

          if (shouldSkipDebounce?.call(event) ?? false) {
            startEvent(event, currentGen);
          } else {
            debounceTimer = Timer(duration, () {
              debounceTimer = null;
              if (currentGen == generation && !controller.isClosed) {
                startEvent(event, currentGen);
              }
            });
          }
        },
        onError: controller.addError,
        onDone: () {
          outerDone = true;
          closeIfDone();
        },
      );
    },
    onCancel: () async {
      generation += 1;
      debounceTimer?.cancel();
      debounceTimer = null;
      final futures = <Future<void>>[
        if (innerSub case final sub?) sub.cancel(),
        if (outerSub case final sub?) sub.cancel(),
      ];
      innerSub = null;
      outerSub = null;
      await Future.wait(futures);
    },
  );

  return controller.stream;
}
