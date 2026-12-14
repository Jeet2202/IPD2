import 'package:flutter_test/flutter_test.dart';
import 'package:oops/models/service_model.dart';
import 'package:oops/shared/utils/service_rating.dart';

ServiceModel _svc({double? rating, int? reviews}) => ServiceModel(
      id: '1',
      categoryId: 'c',
      name: 'Fan repair',
      slug: 'fan-repair',
      image: '',
      basePrice: 100,
      rating: rating,
      reviewCount: reviews,
    );

void main() {
  test('no rating from the backend means nothing is shown', () {
    final s = _svc();
    expect(s.hasRealRating, isFalse);
    expect(s.ratingLabel, isNull);
  });

  test('a real rating with reviews is formatted', () {
    expect(_svc(rating: 4.6, reviews: 12).ratingLabel, '4.6 (12)');
    expect(_svc(rating: 4.86, reviews: 1500).ratingLabel, '4.9 (1.5k)');
  });

  test('a real rating without a review count still shows the stars', () {
    expect(_svc(rating: 4.5).ratingLabel, '4.5');
  });

  test('zero rating is treated as no rating', () {
    expect(_svc(rating: 0, reviews: 0).hasRealRating, isFalse);
  });
}
