import 'dart:async';

import 'package:app/prototype/blocs/event_transformers.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

final class _DebounceTestBloc extends Bloc<String, List<String>> {
  new({
    required EventTransformer<String> transformer,
    Future<void> Function(String event)? work,
  }) : super(const []) {
    on<String>((event, emit) async {
      if (work != null) await work(event);
      if (emit.isDone) return;
      emit([...state, event]);
    }, transformer: transformer);
  }
}

void main() {
  group("debounceRestartable", () {
    blocTest<_DebounceTestBloc, List<String>>(
      "debounces rapid bursts into the trailing event",
      build: () => _DebounceTestBloc(
        transformer: debounceRestartable(const Duration(milliseconds: 30)),
      ),
      act: (bloc) => bloc
        ..add("c")
        ..add("ca")
        ..add("calc"),
      wait: const Duration(milliseconds: 80),
      expect: () => const [
        ["calc"],
      ],
    );

    blocTest<_DebounceTestBloc, List<String>>(
      "executes immediately and cancels pending debounce when shouldSkipDebounce is true",
      build: () => _DebounceTestBloc(
        transformer: debounceRestartable(
          const Duration(milliseconds: 50),
          shouldSkipDebounce: (event) => event == "clear",
        ),
      ),
      act: (bloc) => bloc
        ..add("pending")
        ..add("clear"),
      wait: const Duration(milliseconds: 80),
      expect: () => const [
        ["clear"],
      ],
    );

    blocTest<_DebounceTestBloc, List<String>>(
      "behaves as restartable when duration is zero",
      build: () {
        final firstGate = Completer<void>();
        final secondGate = Completer<void>();
        return _DebounceTestBloc(
          transformer: debounceRestartable(Duration.zero),
          work: (event) async {
            if (event == "first") {
              await firstGate.future;
            } else {
              firstGate.complete();
              secondGate.complete();
              await secondGate.future;
            }
          },
        );
      },
      act: (bloc) async {
        bloc.add("first");
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add("second");
      },
      wait: const Duration(milliseconds: 40),
      expect: () => const [
        ["second"],
      ],
    );
  });
}
