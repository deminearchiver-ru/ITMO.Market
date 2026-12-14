import 'package:flutter/foundation.dart';

/// Strategy for handling user confirmation of an install or uninstall session.
enum Confirmation {
  /// Confirmation is deferred via a high-priority notification using
  /// [NotificationData]. This is Ackpine's default.
  deferred,

  /// Confirmation activity is launched immediately without showing a
  /// notification.
  immediate,
}

/// Configuration for the high-priority notification shown when
/// [Confirmation.deferred] is used.
@immutable
final class NotificationData {
  /// Creates a [NotificationData].
  ///
  /// Any omitted field falls back to Ackpine's built-in default.
  const new({this.title, this.contentText, this.iconResId});

  /// Default notification configuration using Ackpine's built-in title, text,
  /// and icon (`android.R.drawable.ic_dialog_alert`).
  static const NotificationData defaultData = NotificationData();

  /// Notification title, or `null` to use Ackpine's default title.
  final String? title;

  /// Notification content text, or `null` to use Ackpine's default text.
  final String? contentText;

  /// Android `@DrawableRes` resource ID for the notification icon, or `null`
  /// to use Ackpine's default icon.
  final int? iconResId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationData &&
          title == other.title &&
          contentText == other.contentText &&
          iconResId == other.iconResId;

  @override
  int get hashCode => Object.hash(title, contentText, iconResId);

  @override
  String toString() =>
      "NotificationData("
      "title: $title, "
      "contentText: $contentText, "
      "iconResId: $iconResId"
      ")";
}
