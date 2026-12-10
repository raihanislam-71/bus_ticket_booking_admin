import 'package:bus_ticket_booking_admin/features/reviews/views/reviews_rating.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('missing review ratings default to zero', () {
    expect(reviewRatingValue(null), 0);
    expect(reviewRatingValue('not a rating'), 0);
    expect(reviewRatingValue(4), 4);
  });

  test('average uses valid ratings and defaults to zero when none exist', () {
    expect(averageReviewRating(const []), 0);
    expect(
      averageReviewRating([
        {'rating': '4.0'},
        {'rating': '2.0'},
        {'rating': '0.0'},
        {'rating': '6.0'},
      ]),
      3,
    );
  });
}
