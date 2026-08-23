import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_error_view.dart';
import '../../core/design_system/components/app_loader.dart';
import '../../core/design_system/components/app_text_field.dart';
import '../../core/design_system/responsive/responsive_layout.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/extensions/extensions.dart';
import '../view_models/post_view_model.dart';
import 'design_system_showcase_screen.dart';
import 'widgets/app_language_switcher.dart';
import 'widgets/create_post_dialog.dart';
import 'widgets/post_card_widget.dart';

class PostFeedScreen extends StatefulWidget {
  const PostFeedScreen({super.key});

  @override
  State<PostFeedScreen> createState() => _PostFeedScreenState();
}

class _PostFeedScreenState extends State<PostFeedScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostViewModel>().fetchPosts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSnackbar(String message) {
    if (!mounted) return;
    context.showInfo(message);
  }

  @override
  Widget build(BuildContext context) {
    final snackbarMsg = context.selectPost((vm) => vm.snackbarMessage);
    final isOnline = context.selectPost((vm) => vm.isOnline);
    final isDarkMode = context.isDarkMode;
    final l10n = context.l10n;

    if (snackbarMsg != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _handleSnackbar(snackbarMsg);
          context.read<PostViewModel>().clearSnackbarMessage();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.sm,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.postsFeedTitle,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const Text(
              'Organization Boilerplate',
              style: TextStyle(fontSize: 10, color: AppColors.gray500),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
        actions: [
          const AppLanguageSwitcher(),
          IconButton(
            key: const Key('btn_open_showcase'),
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Design System Showcase',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: DesignSystemShowcaseScreen.routeName),
                  builder: (_) => const DesignSystemShowcaseScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: l10n.toggleTheme,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: context.toggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services_outlined),
            tooltip: l10n.clearCache,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () => context.read<PostViewModel>().clearMemoryCache(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () => context.refreshPosts(),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      floatingActionButton: context.postError != null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => CreatePostDialog.show(
                context,
                onSubmit: context.read<PostViewModel>().createPost,
              ),
              icon: const Icon(Icons.add),
              label: Text(l10n.newPost),
            ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            color: isOnline
                ? (isDarkMode ? Colors.green.shade900 : Colors.green.shade50)
                : (isDarkMode ? Colors.deepOrange.shade900 : Colors.orange.shade50),
            child: Row(
              children: [
                Icon(
                  isOnline ? Icons.cloud_done : Icons.cloud_off,
                  color: isOnline ? AppColors.success : AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOnline ? 'Online Mode (Cloud L3 Active)' : 'Offline Mode (Local L2 Disk Fallback)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isOnline ? AppColors.success : AppColors.error,
                        ),
                      ),
                      Text(
                        isOnline
                            ? 'Multi-tier cache active: L1 RAM ➔ L2 Disk ➔ L3 Cloud'
                            : 'Repository automatically serves requests from local persistence',
                        style: const TextStyle(fontSize: 11, color: AppColors.gray500),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: isOnline,
                  activeTrackColor: AppColors.success,
                  onChanged: (val) => context.read<PostViewModel>().setOnlineMode(val),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppTextField(
              controller: _searchController,
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      tooltip: l10n.clearSearch,
                      onPressed: () {
                        _searchController.clear();
                        context.read<PostViewModel>().setSearchQuery('');
                      },
                    )
                  : null,
              onChanged: (val) => context.read<PostViewModel>().setSearchQuery(val),
            ),
          ),
          Expanded(
            child: _buildBody(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (context.isPostsLoading) {
      return const AppLoader(message: 'Querying repository caching cascade...');
    }

    final postError = context.postError;
    if (postError != null) {
      return AppErrorView(
        title: 'Repository Fetch Failed',
        message: postError,
        retryLabel: context.l10n.retry,
        onRetry: () => context.refreshPosts(),
      );
    }

    final posts = context.selectPost((vm) => vm.posts);
    if (posts.isEmpty) {
      return SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.inbox_outlined, size: 64, color: AppColors.gray400),
                const SizedBox(height: AppSpacing.md),
                Text(
                  context.l10n.noPostsFound,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.gray500),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: context.l10n.createFirstPost,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => CreatePostDialog.show(
                    context,
                    onSubmit: context.read<PostViewModel>().createPost,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ResponsiveLayout(
      mobile: ListView.separated(
        cacheExtent: 1000.0,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: posts.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostCardWidget(
            key: ValueKey(post.id),
            post: post,
            onToggleFavorite: () =>
                context.read<PostViewModel>().toggleFavorite(post.id),
            onDelete: () => context.read<PostViewModel>().deletePost(post.id),
          );
        },
      ),
      tablet: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpacing.lg,
          mainAxisSpacing: AppSpacing.lg,
          childAspectRatio: 1.25,
        ),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostCardWidget(
            post: post,
            onToggleFavorite: () => context.read<PostViewModel>().toggleFavorite(post.id),
            onDelete: () => context.read<PostViewModel>().deletePost(post.id),
          );
        },
      ),
      desktop: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.xl),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: AppSpacing.xl,
          mainAxisSpacing: AppSpacing.xl,
        ),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostCardWidget(
            post: post,
            onToggleFavorite: () => context.read<PostViewModel>().toggleFavorite(post.id),
            onDelete: () => context.read<PostViewModel>().deletePost(post.id),
          );
        },
      ),
    );
  }
}
