import 'package:flutter/foundation.dart';

/// Identifier for a specific Android component (activity, service, receiver,
/// or content provider) consisting of its [packageName] and [className].
@immutable
final class ComponentName {
  /// Creates a [ComponentName].
  const new(this.packageName, this.className);

  /// Package name containing the component.
  final String packageName;

  /// Fully-qualified class name of the component.
  final String className;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComponentName &&
          packageName == other.packageName &&
          className == other.className;

  @override
  int get hashCode => Object.hash(packageName, className);

  @override
  String toString() => "ComponentName($packageName/$className)";
}
