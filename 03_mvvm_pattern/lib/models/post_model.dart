/// Canonical PostModel entity for MVVM architecture pattern.
class PostModel {
  final String id;
  final String title;
  final String body;
  final String author;
  final bool isFavorite;
  final DateTime createdAt;
  final String dataSourceOrigin;

  const PostModel({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    this.isFavorite = false,
    required this.createdAt,
    this.dataSourceOrigin = 'Local Memory',
  });

  PostModel copyWith({
    String? id,
    String? title,
    String? body,
    String? author,
    bool? isFavorite,
    DateTime? createdAt,
    String? dataSourceOrigin,
  }) {
    return PostModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      dataSourceOrigin: dataSourceOrigin ?? this.dataSourceOrigin,
    );
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      author: json['author'] as String,
      isFavorite: (json['isFavorite'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      dataSourceOrigin: (json['dataSourceOrigin'] as String?) ?? 'Local Memory',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'author': author,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'dataSourceOrigin': dataSourceOrigin,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PostModel &&
        other.id == id &&
        other.title == title &&
        other.body == body &&
        other.author == author &&
        other.isFavorite == isFavorite &&
        other.createdAt == createdAt &&
        other.dataSourceOrigin == dataSourceOrigin;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        body,
        author,
        isFavorite,
        createdAt,
        dataSourceOrigin,
      );

  @override
  String toString() {
    return 'PostModel(id: $id, title: $title, author: $author, isFavorite: $isFavorite, origin: $dataSourceOrigin)';
  }
}
