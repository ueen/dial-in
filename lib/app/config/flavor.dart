/// Build flavour, set at compile time:
/// `flutter run --dart-define-from-file=config/dev.json`.
enum Flavor {
  dev,
  prod
  ;

  static const Flavor current = String.fromEnvironment('FLAVOR') == 'prod'
      ? Flavor.prod
      : Flavor.dev;

  bool get isDev => this == Flavor.dev;
}

/// Error reporting stays off until the owner decides on a service.
const bool errorReportingEnabled = bool.fromEnvironment('ERROR_REPORTING');
