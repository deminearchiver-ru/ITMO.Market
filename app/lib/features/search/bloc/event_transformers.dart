import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:stream_transform/stream_transform.dart';

/// Debounces incoming events by [duration] and processes only the latest event
/// using `package:bloc_concurrency`'s [restartable].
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
