/// Presentation switch for sample data.
///
/// ON (the default while the app is being demoed): screens that have no real
/// backend data yet (wallet, payouts, earnings with no finished jobs, service
/// ratings) show clearly sample figures so the app can be presented.
/// OFF (release builds): those screens show an honest empty/"coming soon" state
/// and never invent numbers.
///
///   flutter run                                  -> demo data ON
///   flutter build apk --dart-define=DEMO_DATA=false   -> demo data OFF
class DemoMode {
  DemoMode._();

  static const bool enabled =
      bool.fromEnvironment('DEMO_DATA', defaultValue: true);

  static int _hash(String s) {
    var h = 0;
    for (final c in s.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h;
  }

  /// Stable pseudo-rating (4.3 to 4.9) for a service name, demo only.
  static double? sampleRating(String key) =>
      enabled ? 4.3 + (_hash(key) % 7) / 10 : null;

  /// Stable pseudo review count (24 to 480), demo only.
  static int? sampleReviews(String key) =>
      enabled ? 24 + (_hash('r$key') % 457) : null;
}
