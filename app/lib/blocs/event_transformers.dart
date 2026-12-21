import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:stream_transform/stream_transform.dart';

/// Debounces incoming events by [duration] and processes only the latest event
/// using `package:bloc_concurrency`'s [restartable].
///
/// When [shouldSkipDebounce] returns `true` for an event (for example clearing
/// or explicitly submitting a search), any pending debounce timer is cancelled
/// and the event flows immediately to [restartable], cancelling any in-flight
/// handler.
EventTransformer<E> debounceRestartable<E extends Object?>(
  Duration duration, {
  bool Function(E event)? shouldSkipDebounce,
}) {
  if (duration <= Duration.zero) return restartable<E>();
  final restart = restartable<E>();
  if (shouldSkipDebounce == null) {
    return (events, mapper) => restart(events.debounce(duration), mapper);
  }
  return (events, mapper) {
    final debounced = events.switchMap(
      (event) => shouldSkipDebounce(event)
          ? Stream.value(event)
          : _delayedEvent(duration, event),
    );
    return restart(debounced, mapper);
  };
}

/// Emits [event] after [duration], cancelling the underlying [Timer] if the
/// subscription is cancelled (for example when `switchMap` supersedes it or
/// the bloc closes).
Stream<E> _delayedEvent<E extends Object?>(Duration duration, E event) {
  Timer? timer;
  late final StreamController<E> controller;
  controller = StreamController<E>(
    sync: true,
    onListen: () {
      timer = Timer(duration, () {
        timer = null;
        if (!controller.isClosed) {
          controller.add(event);
          unawaited(controller.close());
        }
      });
    },
    onCancel: () {
      timer?.cancel();
      timer = null;
    },
  );
  return controller.stream;
}
