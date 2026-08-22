import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'repositories/post_repository.dart';
import 'view_models/post_view_model.dart';
import 'views/post_screen.dart';

void main() {
  runApp(const MvvmApp());
}

/// Root Application Widget for MVVM Pattern Boilerplate.
class MvvmApp extends StatefulWidget {
  final PostViewModel? viewModel;
  final PostRepository? repository;

  const MvvmApp({
    super.key,
    this.viewModel,
    this.repository,
  });

  @override
  State<MvvmApp> createState() => _MvvmAppState();
}

class _MvvmAppState extends State<MvvmApp> {
  late final PostViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ??
        PostViewModel(
          repository: widget.repository ?? PostRepositoryImpl(),
        );
  }

  @override
  void dispose() {
    if (widget.viewModel == null) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PostScreen(viewModel: _viewModel),
    );
  }
}
