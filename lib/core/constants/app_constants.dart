/// Application-wide configuration constants for Rasidy.
///
/// Centralises the working application name and default MVP settings so no
/// feature file hard-codes configuration literals.
abstract final class AppConstants {
  /// Working application name (PRD document control).
  static const String appName = 'Rasidy';

  /// Default ISO 4217 currency code.
  static const String defaultCurrency = 'EGP';

  /// Default day of the month on which a monthly plan period begins (1..28).
  static const int defaultPlanStartDay = 1;

  /// Default interval in days before a container is flagged as due for rebalance.
  static const int defaultRebalanceReminderDays = 14;

  /// Default number of rows per database log page.
  static const int defaultPageSize = 50;

  /// Local SQLite database filename.
  static const String databaseFileName = 'rasid.sqlite';

  /// Identifier written to exported JSON backup files.
  static const String backupFormatName = 'rasid-backup';

  /// Default background timeout in seconds before app lock engages.
  static const int defaultLockTimeoutSeconds = 60;
}
