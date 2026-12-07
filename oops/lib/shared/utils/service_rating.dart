import '../../models/service_model.dart';

/// `ServiceModel` falls back to rating 4.8 / 120 reviews when the API sends
/// neither. That pair is a placeholder, not customer feedback, so the UI must
/// not present it as one. (The proper fix is a nullable model field; until the
/// team makes that change, the UI hides the exact default pair.)
extension ServiceRatingDisplay on ServiceModel {
  bool get hasRealRating =>
      reviewCount > 0 && !(rating == 4.8 && reviewCount == 120);

  /// "4.8 (1.2k)" style label, or null when there is no real rating.
  String? get ratingLabel {
    if (!hasRealRating) return null;
    final count = reviewCount >= 1000
        ? '${(reviewCount / 1000).toStringAsFixed(1)}k'
        : '$reviewCount';
    return '${rating.toStringAsFixed(1)} ($count)';
  }
}
