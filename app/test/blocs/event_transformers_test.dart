import 'dart:async';

import 'package:app/blocs/event_transformers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final class _TestBloc extends Bloc<String, List<String>> {
  new({
    required EventTransformer<String> transformer,
    required Future<void> Function(String event) work,
  }) : super(const []) {
    on<String>((event, emit) async {
      await work(event);
      emit([...state, event]);
    }, transformer: transformer);
  }
}

void main() {
  group("event transformers", () {
    test(
      "droppable drops overlapping events until active one completes",
      () async {
        final firstGate = Completer<void>();
        final bloc = _TestBloc(
          transformer: droppable(),
          work: (event) async {
            if (event == "a") await firstGate.future;
          },
        );
        addTearDown(bloc.close);

        bloc
          ..add("a")
          ..add("b")
          ..add("c");
        await Future<void>.delayed(const Duration(milliseconds: 10));
        firstGate.complete();
        await Future<void>.delayed(const Duration(milliseconds: 10));

        bloc.add("d");
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(bloc.state, ["a", "d"]);
      },
    );

    test("restartable cancels superseded in-flight handlers", () async {
      final firstGate = Completer<void>();
      final secondGate = Completer<void>();
      final bloc = _TestBloc(
        transformer: restartable(),
        work: (event) async {
          if (event == "a") await firstGate.future;
          if (event == "b") await secondGate.future;
        },
      );
      addTearDown(bloc.close);

      bloc.add("a");
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add("b");
      await Future<void>.delayed(const Duration(milliseconds: 10));

      firstGate.complete();
      secondGate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state, ["b"]);
    });

    test(
      "debounceRestartable debounces bursts and honors shouldSkipDebounce",
      () async {
        final bloc = _TestBloc(
          transformer: debounceRestartable(
            const Duration(milliseconds: 40),
            shouldSkipDebounce: (event) => event == "clear",
          ),
          work: (_) async {},
        );
        addTearDown(bloc.close);

        bloc
          ..add("c")
          ..add("ca")
          ..add("calc");
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(bloc.state, ["calc"]);

        // Pending debounced event is cancelled by immediate "clear".
        bloc
          ..add("pending")
          ..add("clear");
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(bloc.state, ["calc", "clear"]);
      },
    );
  });
}
