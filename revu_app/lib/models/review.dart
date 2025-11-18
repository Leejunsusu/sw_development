class Review {
  final int? id;
  final int contentId;
  final double rating; // 1.0 ~ 5.0
  final String comment;
  final String? memorableQuote;
  final DateTime watchedAt;

  Review({
    this.id,
    required this.contentId,
    required this.rating,
    required this.comment,
    this.memorableQuote,
    required this.watchedAt,
  });

  // JSON으로 변환
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contentId': contentId,
      'rating': rating,
      'comment': comment,
      'memorableQuote': memorableQuote,
      'watchedAt': watchedAt.toIso8601String(),
    };
  }

  // JSON에서 객체 생성
  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'],
      contentId: map['contentId'],
      rating: map['rating'],
      comment: map['comment'],
      memorableQuote: map['memorableQuote'],
      watchedAt: DateTime.parse(map['watchedAt']),
    );
  }
}