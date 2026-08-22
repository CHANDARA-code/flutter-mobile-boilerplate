import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_error_view.dart';
import '../../core/design_system/components/app_loader.dart';
import '../../core/design_system/components/app_text_field.dart';
import '../../core/design_system/responsive/responsive_layout.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../view_models/post_view_model.dart';
import '../view_models/theme_view_model.dart';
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postVm = context.watch<PostViewModel>();
    final themeVm = context.watch<ThemeViewModel>();
    final l10n = AppLocalizations.of(context);

    if (postVm.snackbarMessage != null) {
      final msg = postVm.snackbarMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _handleSnackbar(msg);
          postVm.clearSnackbarMessage();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n?.postsFeedTitle ?? 'Posts Feed'),
            const Text(
              'Organization Boilerplate',
              style: TextStyle(fontSize: 10, color: AppColors.gray500),
            ),
          ],
        ),
        actions: [
          const AppLanguageSwitcher(),
          IconButton(
            key: const Key('btn_open_showcase'),
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Design System Showcase',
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
            icon: Icon(themeVm.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: l10n?.toggleTheme ?? 'Toggle Light/Dark Theme',
            onPressed: themeVm.toggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services_outlined),
            tooltip: l10n?.clearCache ?? 'Clear L1 RAM Cache',
            onPressed: postVm.clearMemoryCache,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n?.refresh ?? 'Force Cloud Refresh',
            onPressed: () => postVm.fetchPosts(forceRefresh: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CreatePostDialog.show(
          context,
          onSubmit: postVm.createPost,
        ),
        icon: const Icon(Icons.add),
        label: Text(l10n?.newPost ?? 'New Post'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            color: postVm.isOnline
                ? (themeVm.isDarkMode ? Colors.green.shade900 : Colors.green.shade50)
                : (themeVm.isDarkMode ? Colors.deepOrange.shade900 : Colors.orange.shade50),
            child: Row(
              children: [
                Icon(
                  postVm.isOnline ? Icons.cloud_done : Icons.cloud_off,
                  color: postVm.isOnline ? AppColors.success : AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        postVm.isOnline ? 'Online Mode (Cloud L3 Active)' : 'Offline Mode (Local L2 Disk Fallback)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: postVm.isOnline ? AppColors.success : AppColors.error,
                        ),
                      ),
                      Text(
                        postVm.isOnline
                            ? 'Multi-tier cache active: L1 RAM ➔ L2 Disk ➔ L3 Cloud'
                            : 'Repository automatically serves requests from local persistence',
                        style: const TextStyle(fontSize: 11, color: AppColors.gray500),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: postVm.isOnline,
                  activeTrackColor: AppColors.success,
                  onChanged: postVm.setOnlineMode,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppTextField(
              controller: _searchController,
              hintText: l10n?.searchHint ?? 'Search posts by title, body, or author...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      tooltip: l10n?.clearSearch ?? 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        postVm.setSearchQuery('');
                      },
                    )
                  : null,
              onChanged: postVm.setSearchQuery,
            ),
          ),
          Expanded(
            child: _buildBody(postVm, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(PostViewModel vm, AppLocalizations? l10n) {
    if (vm.isLoading) {
      return const AppLoader(message: 'Querying repository caching cascade...');
    }

    if (vm.errorMessage != null) {
      return AppErrorView(
        title: 'Repository Fetch Failed',
        message: vm.errorMessage!,
        onRetry: () => vm.fetchPosts(forceRefresh: true),
      );
    }

    final posts = vm.posts;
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
                  l10n?.noPostsFound ?? 'No posts found.',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.gray500),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n?.createFirstPost ?? 'Create First Post',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => CreatePostDialog.show(
                    context,
                    onSubmit: vm.createPost,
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
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        itemCount: posts.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostCardWidget(
            post: post,
            onToggleFavorite: () => vm.toggleFavorite(post.id),
            onDelete: () => vm.deletePost(post.id),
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
            onToggleFavorite: () => vm.toggleFavorite(post.id),
            onDelete: () => vm.deletePost(post.id),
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
            onToggleFavorite: () => vm.toggleFavorite(post.id),
            onDelete: () => vm.deletePost(post.id),
          );
        },
      ),
    );
  }
}
