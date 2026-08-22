import 'package:flutter/material.dart';
import '../entity/post_entity.dart';
import '../presenter/post_presenter.dart';

/// Contract interface for the VIPER View component.
abstract class PostViewContract {
  void showLoading();
  void hideLoading();
  void showPosts(List<PostEntity> posts);
  void showError(String message);
  void hideError();
}

/// Passive View widget implementing [PostViewContract] in VIPER architecture.
class PostScreen extends StatefulWidget {
  final PostPresenterContract presenter;

  const PostScreen({super.key, required this.presenter});

  @override
  State<PostScreen> createState() => PostScreenState();
}

class PostScreenState extends State<PostScreen> implements PostViewContract {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  List<PostEntity> _posts = const [];

  @override
  void initState() {
    super.initState();
    if (widget.presenter is PostPresenter) {
      (widget.presenter as PostPresenter).view = this;
    }
    widget.presenter.viewDidLoad();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- PostViewContract Implementation ---

  @override
  void showLoading() {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
  }

  @override
  void hideLoading() {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void showPosts(List<PostEntity> posts) {
    if (mounted) {
      setState(() {
        _posts = posts;
      });
    }
  }

  @override
  void showError(String message) {
    if (mounted) {
      setState(() {
        _errorMessage = message;
      });
    }
  }

  @override
  void hideError() {
    if (mounted) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  void _showCreatePostDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final authorController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create New Post'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('create_post_title_field'),
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('create_post_body_field'),
                  controller: bodyController,
                  decoration: const InputDecoration(labelText: 'Body'),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('create_post_author_field'),
                  controller: authorController,
                  decoration: const InputDecoration(labelText: 'Author'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              key: const Key('cancel_create_button'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: const Key('submit_create_button'),
              onPressed: () {
                final title = titleController.text.trim();
                final body = bodyController.text.trim();
                final author = authorController.text.trim();
                if (title.isNotEmpty && body.isNotEmpty && author.isNotEmpty) {
                  widget.presenter.onCreatePostRequested(
                    title: title,
                    body: body,
                    author: author,
                  );
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VIPER Posts', key: Key('app_title')),
        elevation: 2,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              key: const Key('search_text_field'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search posts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        key: const Key('clear_search_button'),
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          widget.presenter.onSearchQueryChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (query) {
                widget.presenter.onSearchQueryChanged(query);
              },
            ),
          ),
          if (_errorMessage != null && _errorMessage!.isNotEmpty)
            Container(
              key: const Key('error_banner'),
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade400),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      key: const Key('error_message_text'),
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                  ElevatedButton(
                    key: const Key('retry_button'),
                    onPressed: () {
                      widget.presenter.onRetryTapped();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (_isLoading && _posts.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      key: Key('loading_indicator'),
                    ),
                  );
                }

                if (_posts.isEmpty) {
                  return const Center(
                    child: Text(
                      'No posts found',
                      key: Key('empty_state_text'),
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    widget.presenter.onRefreshRequested();
                  },
                  child: ListView.separated(
                    key: const Key('post_list_view'),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: _posts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final post = _posts[index];
                      return Card(
                        key: Key('post_card_${post.id}'),
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => widget.presenter.onPostTapped(context, post),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        post.title,
                                        key: Key('post_title_${post.id}'),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      key: Key('favorite_button_${post.id}'),
                                      icon: Icon(
                                        post.isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        key: Key('favorite_icon_${post.id}'),
                                        color: post.isFavorite ? Colors.red : null,
                                      ),
                                      onPressed: () {
                                        widget.presenter.onFavoriteToggled(post.id);
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  post.body,
                                  key: Key('post_body_${post.id}'),
                                  style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'By ${post.author}',
                                      key: Key('post_author_${post.id}'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      post.dataSourceOrigin,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.blueGrey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('create_post_fab'),
        onPressed: _showCreatePostDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
