import '../../models/service_model.dart';

/// A rating is shown only when the backend actually sent one.
extension ServiceRatingDisplay on ServiceModel {
  bool get hasRealRating => rating != null && rating! > 0;

  /// "4.8 (1.2k)" style label, or null when there is no real rating.
  String? get ratingLabel {
    if (!hasRealRating) return null;
    final n = reviewCount ?? 0;
    if (n <= 0) return rating!.toStringAsFixed(1);
    final count = n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';
    return '${rating!.toStringAsFixed(1)} ($count)';
  }
}
