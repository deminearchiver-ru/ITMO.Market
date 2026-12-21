import 'package:app/models/api_validation_error.dart';

/// Base exception for all errors produced by the ITMO.Market data layer.
///
/// Use Dart 3 `switch` expressions or typed `on` clauses to handle failure
/// categories cleanly in BLoCs.
sealed class const MarketException({
  required final String message,
  final Object? cause,
  final StackTrace? stackTrace,
}) implements Exception {
  @override
  String toString() => "$runtimeType: $message";
}

/// Thrown when a request cannot reach the server due to transport or network
/// failure (offline device, DNS failure, dropped connection, TLS error).
final class const MarketNetworkException({
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketException;

/// Thrown when a request exceeds the configured client timeout.
final class const MarketTimeoutException({
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketException;

/// Thrown when the server response cannot be parsed into the expected DTO.
final class const MarketDeserializationException({
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketException;

/// Base exception for non-2xx HTTP responses returned by the server.
sealed class const MarketStatusException({
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketException {
  /// HTTP status code returned by the server.
  int get statusCode;

  @override
  String toString() => "$runtimeType($statusCode): $message";
}

/// Thrown when the requested resource does not exist (HTTP 404).
final class const MarketNotFoundException({
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketStatusException {
  @override
  int get statusCode => 404;
}

/// Thrown when the server rejects request parameters or payloads (HTTP 400 or
/// HTTP 422).
final class const MarketValidationException({
  @override required final int statusCode,
  required super.message,
  final List<ApiValidationError> errors = const [],
  super.cause,
  super.stackTrace,
}) extends MarketStatusException;

/// Thrown when an endpoint requires authentication or denies access (HTTP 401
/// or HTTP 403).
final class const MarketUnauthorizedException({
  @override required final int statusCode,
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketStatusException;

/// Thrown when a request conflicts with existing server state (HTTP 409).
final class const MarketConflictException({
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketStatusException {
  @override
  int get statusCode => 409;
}

/// Thrown when the server fails with an internal error (HTTP 5xx).
final class const MarketServerException({
  @override required final int statusCode,
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketStatusException;

/// Thrown for any other unexpected non-2xx HTTP status code.
final class const MarketHttpException({
  @override required final int statusCode,
  required super.message,
  super.cause,
  super.stackTrace,
}) extends MarketStatusException;
