import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:toast/toast.dart';

class _FakeToastPlatform extends ToastPlatform {
  final List<String> events = [];

  @override
  void show(String message, {ToastDuration duration = .short}) {
    events.add("show:$message:${duration.name}");
  }

  @override
  void cancel() {
    events.add("cancel");
  }
}

class _InvalidToastPlatform implements ToastPlatform {
  @override
  void show(String message, {ToastDuration duration = .short}) {}

  @override
  void cancel() {}
}

class _MockPlatformWithMixin
    with MockPlatformInterfaceMixin
    implements ToastPlatform {
  final List<String> events = [];

  @override
  void show(String message, {ToastDuration duration = .short}) {
    events.add("mock_show:$message:${duration.name}");
  }

  @override
  void cancel() {
    events.add("mock_cancel");
  }
}

void main() {
  late ToastPlatform initialPlatform;

  setUp(() {
    initialPlatform = ToastPlatform.instance;
  });

  tearDown(() {
    ToastPlatform.instance = initialPlatform;
  });

  group("ToastPlatform", () {
    test("defaults to a safe no-op implementation on non-Android hosts", () {
      expect(() => Toast.show("Hello"), returnsNormally);
      expect(Toast.cancel, returnsNormally);
    });

    test("rejects implementations that do not extend ToastPlatform", () {
      expect(
        () => ToastPlatform.instance = _InvalidToastPlatform(),
        throwsA(isA<AssertionError>()),
      );
    });

    test("accepts mocks using MockPlatformInterfaceMixin", () {
      final mock = _MockPlatformWithMixin();
      ToastPlatform.instance = mock;

      Toast.show("Mocked", duration: .long);
      Toast.cancel();

      expect(mock.events, ["mock_show:Mocked:long", "mock_cancel"]);
    });
  });

  group("Toast", () {
    late _FakeToastPlatform fake;

    setUp(() {
      fake = _FakeToastPlatform();
      ToastPlatform.instance = fake;
    });

    test("delegates show with default short duration", () {
      Toast.show("Installed");

      expect(fake.events, ["show:Installed:short"]);
    });

    test("delegates show with long duration", () {
      Toast.show("Download failed", duration: .long);

      expect(fake.events, ["show:Download failed:long"]);
    });

    test("preserves explicit manual cancel then show order", () {
      Toast.show("First");
      Toast.cancel();
      Toast.show("Second");

      expect(fake.events, ["show:First:short", "cancel", "show:Second:short"]);
    });

    test("cancels before showing when cancelCurrent is true", () {
      Toast.show("Replaced", duration: .long, cancelCurrent: true);

      expect(fake.events, ["cancel", "show:Replaced:long"]);
    });
  });
}
