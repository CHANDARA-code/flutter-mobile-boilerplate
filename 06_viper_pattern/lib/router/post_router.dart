import 'package:flutter/material.dart';
import '../entity/post_entity.dart';
import '../interactor/post_interactor.dart';
import '../presenter/post_presenter.dart';
import '../view/post_view.dart';

/// Contract for navigation and wireframing in VIPER architecture.
abstract class PostRouterContract {
  void navigateToPostDetail(BuildContext context, PostEntity post);
  void showCreatePostModal(BuildContext context, PostPresenterContract presenter);
}

/// VIPER Router handling navigation and module assembly.
class PostRouter implements PostRouterContract {
  /// Static factory method assembling all VIPER components and wireframe contracts.
  static Widget createPostModule({PostDataSource? dataSource}) {
    final interactor = PostInteractor(dataSource: dataSource);
    final router = PostRouter();
    final presenter = PostPresenter(
      interactor: interactor,
      router: router,
    );
    interactor.presenter = presenter;

    return PostScreen(presenter: presenter);
  }

  @override
  void navigateToPostDetail(BuildContext context, PostEntity post) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(post.title, key: const Key('detail_app_title')),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.title,
                  key: const Key('detail_post_title'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Author: ${post.author}',
                  key: const Key('detail_post_author'),
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 16),
                Text(
                  post.body,
                  key: const Key('detail_post_body'),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void showCreatePostModal(
    BuildContext context,
    PostPresenterContract presenter,
  ) {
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
                  presenter.onCreatePostRequested(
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
}
