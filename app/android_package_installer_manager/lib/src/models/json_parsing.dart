import 'dart:convert';
import 'dart:typed_data';

/// Strict, `dynamic`-free JSON extraction utilities used internally when
/// decoding Kotlin `org.json` payloads.
abstract final class JsonParsing {
  static Map<String, Object?> decodeObject(String json) {
    final decoded = jsonDecode(json);
    if (decoded case final Map<Object?, Object?> raw) {
      return _normalizeMap(raw);
    }
    throw FormatException("Expected JSON object, got ${decoded.runtimeType}");
  }

  static List<T> decodeObjectList<T>(
    String json,
    T Function(Map<String, Object?> map) fromJson,
  ) {
    final decoded = jsonDecode(json);
    if (decoded case final List<Object?> raw) {
      final result = <T>[];
      for (final item in raw) {
        if (item case final Map<Object?, Object?> map) {
          result.add(fromJson(_normalizeMap(map)));
        }
      }
      return List.unmodifiable(result);
    }
    throw FormatException("Expected JSON array, got ${decoded.runtimeType}");
  }

  static String? readString(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final String value => value,
        _ => null,
      };

  static int? readInt(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final int value => value,
        final num value => value.toInt(),
        _ => null,
      };

  static double? readDouble(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final double value => value,
        final num value => value.toDouble(),
        _ => null,
      };

  static bool? readBool(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final bool value => value,
        _ => null,
      };

  static Map<String, Object?>? readMap(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final Map<Object?, Object?> raw => _normalizeMap(raw),
        _ => null,
      };

  static List<String>? readStringList(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final List<Object?> raw => List.unmodifiable(raw.whereType<String>()),
        _ => null,
      };

  static List<int>? readIntList(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        final List<Object?> raw => List.unmodifiable([
          for (final item in raw)
            if (item case final int value)
              value
            else if (item case final num value)
              value.toInt(),
        ]),
        _ => null,
      };

  static List<T>? readObjectList<T>(
    Map<String, Object?> json,
    String key,
    T Function(Map<String, Object?> map) fromJson,
  ) => switch (json[key]) {
    final List<Object?> raw => List.unmodifiable([
      for (final item in raw)
        if (item case final Map<Object?, Object?> map)
          fromJson(_normalizeMap(map)),
    ]),
    _ => null,
  };

  static Uint8List? readBase64Bytes(Map<String, Object?> json, String key) {
    final encoded = readString(json, key);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  static List<Uint8List>? readBase64BytesList(
    Map<String, Object?> json,
    String key,
  ) => switch (json[key]) {
    final List<Object?> raw => List.unmodifiable([
      for (final item in raw)
        if (item case final String encoded) base64Decode(encoded),
    ]),
    _ => null,
  };

  static Map<String, Object?> _normalizeMap(Map<Object?, Object?> raw) =>
      Map.unmodifiable({
        for (final MapEntry(:key, :value) in raw.entries)
          if (key case final String stringKey)
            stringKey: _normalizeValue(value),
      });

  static Object? _normalizeValue(Object? value) => switch (value) {
    final Map<Object?, Object?> map => _normalizeMap(map),
    final List<Object?> list => List<Object?>.unmodifiable(
      list.map(_normalizeValue),
    ),
    _ => value,
  };
}
