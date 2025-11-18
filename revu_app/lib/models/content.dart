class Content {
  final int? id;
  final String title;
  final String category; // 'movie' or 'book'
  final String? imagePath;
  final DateTime createdAt;

  Content({
    this.id,
    required this.title,
    required this.category,
    this.imagePath,
    required this.createdAt,
  });

  // JSON으로 변환 (데이터베이스 저장용)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // JSON에서 객체 생성 (데이터베이스 읽기용)
  factory Content.fromMap(Map<String, dynamic> map) {
    return Content(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      imagePath: map['imagePath'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}