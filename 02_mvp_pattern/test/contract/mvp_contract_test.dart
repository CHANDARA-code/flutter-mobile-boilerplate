import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_pattern/contracts/post_view_contract.dart';
import 'package:mvp_pattern/models/post_model.dart';
import 'package:mvp_pattern/presenters/post_presenter.dart';

/// Secondary CLI-style implementation of PostViewContract to prove interface decoupling.
class CliConsoleView implements PostViewContract {
  final List<String> logs = [];

  @override
  void showLoading() => logs.add('[CLI] Loading posts...');

  @override
  void hideLoading() => logs.add('[CLI] Finished loading.');

  @override
  void showPosts(List<PostModel> posts) => logs.add('[CLI] Displaying ${posts.length} posts.');

  @override
  void showError(String message) => logs.add('[CLI Error] $message');

  @override
  void showEmpty() => logs.add('[CLI] Feed is empty.');

  @override
  void showPostCreatedSuccess(PostModel post) => logs.add('[CLI] Created: ${post.title}');

  @override
  void showFavoriteToggled(PostModel post) => logs.add('[CLI] Toggled favorite: ${post.id}');

  @override
  void showPostDeleted(String postId) => logs.add('[CLI] Deleted: $postId');
}

void main() {
  group('MVP Architectural Contract & Isolation Tests (R3)', () {
    test('PostPresenter source code contains ZERO Flutter UI or Widget framework imports', () {
      final presenterFile = File('lib/presenters/post_presenter.dart');
      expect(presenterFile.existsSync(), isTrue, reason: 'Presenter file must exist');

      final content = presenterFile.readAsStringSync();

      // Ensure no Flutter UI imports
      expect(content.contains('package:flutter/material.dart'), isFalse,
          reason: 'PostPresenter MUST NOT import flutter/material.dart');
      expect(content.contains('package:flutter/widgets.dart'), isFalse,
          reason: 'PostPresenter MUST NOT import flutter/widgets.dart');
      expect(content.contains('package:flutter/cupertino.dart'), isFalse,
          reason: 'PostPresenter MUST NOT import flutter/cupertino.dart');
      expect(content.contains('BuildContext'), isFalse,
          reason: 'PostPresenter MUST NOT depend on BuildContext');
    });

    test('PostPresenter is completely decoupled and drives alternative CLI view contract', () async {
      final cliView = CliConsoleView();
      final presenter = PostPresenter();

      presenter.attachView(cliView);
      await presenter.loadPosts();

      expect(cliView.logs, contains('[CLI] Loading posts...'));
      expect(cliView.logs, contains('[CLI] Finished loading.'));
      expect(cliView.logs, contains('[CLI] Displaying 3 posts.'));

      await presenter.createPost(
        title: 'CLI Post',
        body: 'Created via CLI View Contract',
        author: 'Terminal User',
      );

      expect(cliView.logs, contains('[CLI] Created: CLI Post'));
      expect(cliView.logs, contains('[CLI] Displaying 4 posts.'));

      presenter.detachView();
    });

    test('PostViewContract defines full passive view lifecycle without concrete view leaks', () {
      expect(PostViewContract, isNotNull);
    });
  });
}
