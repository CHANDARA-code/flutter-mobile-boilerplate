import 'package:flutter/material.dart';
import '../controllers/post_controller.dart';
import '../models/post_model.dart';

/// PostDetailView renders the complete content and actions for a single post.
class PostDetailView extends StatelessWidget {
  final PostModel post;
  final PostController controller;

  const PostDetailView({
    super.key,
    required this.post,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // Fetch fresh version of post from controller
        final currentPost = controller.posts.firstWhere(
          (p) => p.id == post.id,
          orElse: () => post,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Post Detail'),
            actions: [
              IconButton(
                key: const Key('detail_favorite_button'),
                icon: Icon(
                  currentPost.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: currentPost.isFavorite ? Colors.red : null,
                ),
                onPressed: () => controller.toggleFavorite(currentPost.id),
              ),
              IconButton(
                key: const Key('detail_delete_button'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _showDeleteConfirmation(context, currentPost.id),
              ),
            ],
          ),
          body: SingleChildScrollView(
            key: const Key('post_detail_scroll_view'),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentPost.title,
                  key: const Key('detail_title'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16.0, color: Colors.grey),
                    const SizedBox(width: 4.0),
                    Text(
                      'By ${currentPost.author}',
                      key: const Key('detail_author'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text(
                        currentPost.dataSourceOrigin,
                        style: const TextStyle(fontSize: 12.0),
                      ),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Text(
                  'Created: ${currentPost.createdAt.toLocal().toString().split('.')[0]}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
                const Divider(height: 32.0),
                Text(
                  currentPost.body,
                  key: const Key('detail_body'),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, String postId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('delete_confirm_dialog'),
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            key: const Key('dialog_cancel_delete_button'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('dialog_confirm_delete_button'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              controller.deletePost(postId);
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
