/// Domain Entity representing a Post
class Post {
  final String id;
  final String title;
  final String body;
  final String author;
  final bool isFavorite;
  final DateTime createdAt;
  final String dataSourceOrigin;

  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    this.isFavorite = false,
    required this.createdAt,
    this.dataSourceOrigin = 'Domain Entity',
  });

  Post copyWith({
    String? id,
    String? title,
    String? body,
    String? author,
    bool? isFavorite,
    DateTime? createdAt,
    String? dataSourceOrigin,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      dataSourceOrigin: dataSourceOrigin ?? this.dataSourceOrigin,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Post &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          body == other.body &&
          author == other.author &&
          isFavorite == other.isFavorite &&
          createdAt == other.createdAt &&
          dataSourceOrigin == other.dataSourceOrigin;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      body.hashCode ^
      author.hashCode ^
      isFavorite.hashCode ^
      createdAt.hashCode ^
      dataSourceOrigin.hashCode;

  @override
  String toString() =>
      'Post(id: $id, title: $title, author: $author, isFavorite: $isFavorite, origin: $dataSourceOrigin)';
}
