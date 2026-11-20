/// Facts about this build shown on Settings and About (S70, S75).
abstract final class AppInfo {
  /// Keep equal to `version:` in pubspec.yaml (without the build number).
  /// A constant, because reading it at runtime needs a package that is not
  /// on the approved list (TECHNICAL_REFERENCES.md).
  static const String version = '1.0.0';
}
