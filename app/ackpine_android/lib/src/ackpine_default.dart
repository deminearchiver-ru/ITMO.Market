import 'ackpine_platform.dart';

/// Default fallback implementation of [AckpinePlatform] used on non-Android
/// platforms and unregistered isolates.
///
/// Overrides no methods so every operation falls back to [AckpinePlatform]'s
/// default [UnimplementedError] implementation.
final class AckpineDefault extends AckpinePlatform;
