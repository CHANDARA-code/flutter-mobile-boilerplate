import 'package:flutter/material.dart';
import 'controllers/post_controller.dart';
import 'l10n/app_localizations.dart';
import 'views/post_list_view.dart';

void main() {
  runApp(const MvcApp());
}

/// Root Application Widget for MVC Pattern Boilerplate.
class MvcApp extends StatefulWidget {
  final PostController? controller;

  const MvcApp({super.key, this.controller});

  @override
  State<MvcApp> createState() => _MvcAppState();
}

class _MvcAppState extends State<MvcApp> {
  late final PostController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? (PostController()..fetchPosts());
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PostListView(controller: _controller),
    );
  }
}
