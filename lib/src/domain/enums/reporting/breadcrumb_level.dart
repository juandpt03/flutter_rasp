/// Severity of a breadcrumb recorded with `RaspReporter.addBreadcrumb`.
enum BreadcrumbLevel {
  debug,
  info,
  warning,
  error,
  fatal;

  String get wireName => name;

  static BreadcrumbLevel fromName(String name) {
    return BreadcrumbLevel.values.firstWhere(
      (level) => level.name == name,
      orElse: () => BreadcrumbLevel.info,
    );
  }
}
