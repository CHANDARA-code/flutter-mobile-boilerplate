import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'presenters/post_presenter.dart';
import 'views/post_screen.dart';

void main() {
  runApp(const MvpApp());
}

/// Root Application Widget for MVP Pattern Boilerplate.
class MvpApp extends StatelessWidget {
  final PostPresenter? presenter;

  const MvpApp({super.key, this.presenter});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PostScreen(presenter: presenter),
    );
  }
}
