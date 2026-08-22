import '../../domain/entities/post.dart';

/// Data Transfer Object (DTO) extending the domain Post entity
class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
    required super.author,
    super.isFavorite = false,
    required super.createdAt,
    super.dataSourceOrigin = 'Remote API',
  });

  factory PostModel.fromJson(Map<String, dynamic> json, {String origin = 'Remote API'}) {
    return PostModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      author: json['author'] as String,
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: json['createdAt'] is String
          ? DateTime.parse(json['createdAt'] as String)
          : (json['createdAt'] as DateTime? ?? DateTime.now()),
      dataSourceOrigin: origin,
    );
  }

  factory PostModel.fromEntity(Post post, {String? origin}) {
    return PostModel(
      id: post.id,
      title: post.title,
      body: post.body,
      author: post.author,
      isFavorite: post.isFavorite,
      createdAt: post.createdAt,
      dataSourceOrigin: origin ?? post.dataSourceOrigin,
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
}
