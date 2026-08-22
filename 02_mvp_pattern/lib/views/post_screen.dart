import 'package:flutter/material.dart';
import '../contracts/post_view_contract.dart';
import '../l10n/app_localizations.dart';
import '../models/post_model.dart';
import '../presenters/post_presenter.dart';

/// Passive View in MVP architecture implementing PostViewContract.
class PostScreen extends StatefulWidget {
  final PostPresenter? presenter;

  const PostScreen({super.key, this.presenter});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> implements PostViewContract {
  late final PostPresenter _presenter;
  final TextEditingController _searchController = TextEditingController();

  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isEmpty = false;

  @override
  void initState() {
    super.initState();
    _presenter = widget.presenter ?? PostPresenter();
    _presenter.attachView(this);
    _presenter.loadPosts();
  }

  @override
  void dispose() {
    _presenter.detachView();
    _searchController.dispose();
    super.dispose();
  }

  // --- PostViewContract Implementation ---

  @override
  void showLoading() {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
  }

  @override
  void hideLoading() {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void showPosts(List<PostModel> posts) {
    if (!mounted) return;
    setState(() {
      _posts = posts;
      _isEmpty = false;
      _errorMessage = null;
    });
  }

  @override
  void showError(String message) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
      _isLoading = false;
    });
  }

  @override
  void showEmpty() {
    if (!mounted) return;
    setState(() {
      _posts = [];
      _isEmpty = true;
      _errorMessage = null;
    });
  }

  @override
  void showPostCreatedSuccess(PostModel post) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final msg = l10n != null ? l10n.postCreatedSuccess(post.title) : 'Created: ${post.title}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void showFavoriteToggled(PostModel post) {
    // Passive reaction; showPosts() already updates the list
  }

  @override
  void showPostDeleted(String postId) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final msg = l10n != null ? l10n.postDeletedSuccess : 'Post deleted successfully';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- UI Widget Build ---

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.postsFeedTitle),
        actions: [
          IconButton(
            key: const Key('refresh_button'),
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () => _presenter.loadPosts(forceRefresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Input Field
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              key: const Key('search_field'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        key: const Key('clear_search_button'),
                        icon: const Icon(Icons.clear),
                        tooltip: l10n.clearSearch,
                        onPressed: () {
                          _searchController.clear();
                          _presenter.searchPosts('');
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
              ),
              onChanged: (val) {
                _presenter.searchPosts(val);
                setState(() {});
              },
            ),
          ),

          // Error State Banner
          if (_errorMessage != null)
            Container(
              key: const Key('error_banner'),
              margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  TextButton(
                    key: const Key('retry_button'),
                    onPressed: () => _presenter.retry(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),

          // Main Feed Body
          Expanded(
            child: _buildFeedBody(l10n),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('create_post_fab'),
        tooltip: l10n.createPost,
        onPressed: () => _showCreatePostDialog(context, l10n),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFeedBody(AppLocalizations l10n) {
    if (_isLoading && _posts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('loading_indicator'),
        ),
      );
    }

    if (_isEmpty && _errorMessage == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox, size: 64.0, color: Colors.grey),
            const SizedBox(height: 12.0),
            Text(
              l10n.noPostsFound,
              key: const Key('empty_state'),
              style: const TextStyle(fontSize: 16.0, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      key: const Key('posts_list_view'),
      itemCount: _posts.length,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      itemBuilder: (context, index) {
        final post = _posts[index];
        return _buildPostCard(context, post, l10n);
      },
    );
  }

  Widget _buildPostCard(BuildContext context, PostModel post, AppLocalizations l10n) {
    return Card(
      key: Key('post_card_${post.id}'),
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  key: Key('favorite_button_${post.id}'),
                  icon: Icon(
                    post.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: post.isFavorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: () => _presenter.toggleFavorite(post.id),
                ),
                IconButton(
                  key: Key('delete_button_${post.id}'),
                  icon: const Icon(Icons.delete_outline, size: 20.0),
                  onPressed: () => _presenter.deletePost(post.id),
                ),
              ],
            ),
            const SizedBox(height: 6.0),
            Text(
              post.body,
              key: Key('post_body_${post.id}'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[800]),
            ),
            const SizedBox(height: 12.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.byAuthor(post.author),
                  key: Key('post_author_${post.id}'),
                  style: TextStyle(
                    fontSize: 12.0,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[600],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                  child: Text(
                    post.dataSourceOrigin,
                    style: TextStyle(
                      fontSize: 11.0,
                      color: Colors.teal.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreatePostDialog(BuildContext context, AppLocalizations l10n) {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('create_post_dialog'),
        title: Text(l10n.createPostTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('post_title_input'),
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: l10n.titleFieldLabel,
                  hintText: l10n.titleFieldHint,
                ),
              ),
              const SizedBox(height: 8.0),
              TextField(
                key: const Key('post_author_input'),
                controller: authorCtrl,
                decoration: InputDecoration(
                  labelText: l10n.authorFieldLabel,
                  hintText: l10n.authorFieldHint,
                ),
              ),
              const SizedBox(height: 8.0),
              TextField(
                key: const Key('post_body_input'),
                controller: bodyCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.contentFieldLabel,
                  hintText: l10n.contentFieldHint,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('dialog_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            key: const Key('dialog_save_button'),
            onPressed: () {
              final title = titleCtrl.text.trim();
              final author = authorCtrl.text.trim();
              final body = bodyCtrl.text.trim();

              if (title.isNotEmpty && author.isNotEmpty && body.isNotEmpty) {
                _presenter.createPost(
                  title: title,
                  author: author,
                  body: body,
                );
                Navigator.of(dialogContext).pop();
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
