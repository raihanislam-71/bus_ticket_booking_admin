double reviewRatingValue(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double averageReviewRating(Iterable<Map<String, String>> reviews) {
  final ratings = reviews
      .map((review) => reviewRatingValue(review['rating']))
      .where((rating) => rating > 0 && rating <= 5)
      .toList();
  if (ratings.isEmpty) return 0;
  return ratings.reduce((total, rating) => total + rating) / ratings.length;
}
