import 'package:flutter/foundation.dart';

/// Business Entity representing Post in VIPER architecture.
@immutable
class PostEntity {
  final String id;
  final String title;
  final String body;
  final String author;
  final bool isFavorite;
  final DateTime createdAt;
  final String dataSourceOrigin;

  const PostEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    this.isFavorite = false,
    required this.createdAt,
    this.dataSourceOrigin = 'Local Memory',
  });

  PostEntity copyWith({
    String? id,
    String? title,
    String? body,
    String? author,
    bool? isFavorite,
    DateTime? createdAt,
    String? dataSourceOrigin,
  }) {
    return PostEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      dataSourceOrigin: dataSourceOrigin ?? this.dataSourceOrigin,
    );
  }

  factory PostEntity.fromJson(Map<String, dynamic> json) {
    return PostEntity(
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
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          body == other.body &&
          author == other.author &&
          isFavorite == other.isFavorite &&
          createdAt == other.createdAt &&
          dataSourceOrigin == other.dataSourceOrigin;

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
  String toString() =>
      'PostEntity(id: $id, title: $title, author: $author, isFavorite: $isFavorite, origin: $dataSourceOrigin)';
}
