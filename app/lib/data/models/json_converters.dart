import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

/// Parses ISO-8601 timestamps from the server as UTC [DateTime] values.
///
/// The SQLite-backed server stores UTC timestamps without timezone metadata, so
/// FastAPI may serialize naive ISO-8601 strings (for example
/// `"2026-12-17T12:00:00"`). [DateTime.parse] treats naive timestamps as local
/// time, so this converter treats timestamps without a timezone suffix as UTC
/// and normalizes offset-bearing timestamps to UTC.
@immutable
final class const UtcDateTimeConverter()
    implements JsonConverter<DateTime, String> {
  static final RegExp _timezoneSuffix = RegExp(
    r"(?:[Zz]|[+-]\d{2}(?::?\d{2})?)$",
  );

  @override
  DateTime fromJson(String json) {
    final trimmed = json.trim();
    return DateTime.parse(
      _timezoneSuffix.hasMatch(trimmed) ? trimmed : "${trimmed}Z",
    ).toUtc();
  }

  @override
  String toJson(DateTime object) => object.toUtc().toIso8601String();
}
