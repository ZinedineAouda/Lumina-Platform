class AdminConfig {
  AdminConfig._();

  /// Default Admin PIN for the Kiosk Mode.
  /// In a production environment, this should be configurable via the parent app
  /// or stored in a secure local database.
  static const String adminPin = '2468';
}
