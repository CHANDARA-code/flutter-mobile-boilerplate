import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/post_model.dart';
import '../view_models/post_view_model.dart';

/// MVVM Post Screen using ListenableBuilder for reactive UI data binding.
class PostScreen extends StatefulWidget {
  final PostViewModel viewModel;

  const PostScreen({super.key, required this.viewModel});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.viewModel.searchQuery;
    widget.viewModel.loadPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.postsFeedTitle),
            actions: [
              IconButton(
                key: const Key('refresh_button'),
                icon: const Icon(Icons.refresh),
                tooltip: l10n.refresh,
                onPressed: () => vm.loadPosts(forceRefresh: true),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Input Bar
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
                              vm.setSearchQuery('');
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
                  onChanged: (val) => vm.setSearchQuery(val),
                ),
              ),

              // Reactive Error Banner
              if (vm.errorMessage != null)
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
                          vm.errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      TextButton(
                        key: const Key('retry_button'),
                        onPressed: () => vm.retry(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),

              // Main Feed Body
              Expanded(
                child: _buildFeedBody(vm, l10n),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('create_post_fab'),
            tooltip: l10n.createPost,
            onPressed: () => _showCreatePostDialog(context, vm, l10n),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildFeedBody(PostViewModel vm, AppLocalizations l10n) {
    if (vm.isLoading && vm.posts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('loading_indicator'),
        ),
      );
    }

    if (vm.filteredPosts.isEmpty && vm.errorMessage == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox, size: 64.0, color: Colors.grey),
            const SizedBox(height: 12.0),
            Text(
              vm.searchQuery.isNotEmpty
                  ? l10n.noPostsFoundMatching(vm.searchQuery)
                  : l10n.noPostsFound,
              key: const Key('empty_state'),
              style: const TextStyle(fontSize: 16.0, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      key: const Key('posts_list_view'),
      itemCount: vm.filteredPosts.length,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      itemBuilder: (context, index) {
        final post = vm.filteredPosts[index];
        return _buildPostCard(context, post, vm, l10n);
      },
    );
  }

  Widget _buildPostCard(
    BuildContext context,
    PostModel post,
    PostViewModel vm,
    AppLocalizations l10n,
  ) {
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
                  onPressed: () => vm.toggleFavorite(post.id),
                ),
                IconButton(
                  key: Key('delete_button_${post.id}'),
                  icon: const Icon(Icons.delete_outline, size: 20.0),
                  onPressed: () => vm.deletePost(post.id),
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
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                  child: Text(
                    post.dataSourceOrigin,
                    style: TextStyle(
                      fontSize: 11.0,
                      color: Colors.indigo.shade700,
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

  void _showCreatePostDialog(BuildContext context, PostViewModel vm, AppLocalizations l10n) {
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
                vm.createPost(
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
