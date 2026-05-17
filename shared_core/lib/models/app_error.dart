/// Defines a catalog of standard error codes for the Daily Spark platform.
enum AppErrorCode {
  // --- Network & Connectivity ---
  /// No internet connection detected.
  noInternet(code: 'network/no-internet', messageKey: 'error.network.no_internet'),
  /// The request timed out.
  timeout(code: 'network/timeout', messageKey: 'error.network.timeout'),
  /// A general server error occurred.
  serverError(code: 'network/server-error', messageKey: 'error.network.server_error'),
  /// Bad or malformed request.
  badRequest(code: 'network/bad-request', messageKey: 'error.network.bad_request'),

  // --- Authentication ---
  /// Invalid email or password.
  invalidCredentials(code: 'auth/invalid-credentials', messageKey: 'error.auth.invalid_credentials'),
  /// User not found.
  userNotFound(code: 'auth/user-not-found', messageKey: 'error.auth.user_not_found'),
  /// The password is too weak.
  weakPassword(code: 'auth/weak-password', messageKey: 'error.auth.weak_password'),
  /// User is not logged in but tried to access a protected resource.
  unauthorized(code: 'auth/unauthorized', messageKey: 'error.auth.unauthorized'),
  /// General login failure.
  loginFailed(code: 'auth/login-failed', messageKey: 'error.auth.login_failed'),

  // --- Pairing ---
  /// The pairing code entered is invalid.
  invalidPairingCode(code: 'pairing/invalid-code', messageKey: 'error.pairing.invalid_code'),
  /// The pairing code entered has expired.
  expiredPairingCode(code: 'pairing/expired-code', messageKey: 'error.pairing.expired_code'),

  // --- Data & Loading ---
  /// Requested data was not found.
  dataNotFound(code: 'data/not-found', messageKey: 'error.data.not_found'),
  /// Failed to load data.
  loadingFailed(code: 'data/loading-failed', messageKey: 'error.data.loading_failed'),
  /// Invalid data format received.
  invalidFormat(code: 'data/invalid-format', messageKey: 'error.data.invalid_format'),
  /// Failed to save or upload data.
  dataSaveFailed(code: 'data/save-failed', messageKey: 'error.data.save_failed'),

  // --- Validation ---
  /// Required fields are missing.
  missingFields(code: 'validation/missing-fields', messageKey: 'error.validation.missing_fields'),
  /// The input provided is invalid.
  invalidInput(code: 'validation/invalid-input', messageKey: 'error.validation.invalid_input'),

  // --- General ---
  /// An unknown error occurred.
  unknown(code: 'general/unknown', messageKey: 'error.general.unknown');

  final String code;
  final String messageKey;

  const AppErrorCode({
    required this.code,
    required this.messageKey,
  });

  /// Factory to get an AppErrorCode from a string code, defaults to unknown.
  static AppErrorCode fromCode(String code) {
    return AppErrorCode.values.firstWhere(
      (e) => e.code == code,
      orElse: () => AppErrorCode.unknown,
    );
  }
}

/// A custom exception class to wrap errors with our standardized [AppErrorCode].
class AppException implements Exception {
  final AppErrorCode code;
  final String? customMessage;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException(
    this.code, {
    this.customMessage,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() {
    final msg = customMessage != null ? ': $customMessage' : '';
    final orig = originalError != null ? ' (Original: $originalError)' : '';
    return 'AppException[${code.code}]$msg$orig';
  }
}
