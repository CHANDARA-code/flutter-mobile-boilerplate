import 'package:flutter/material.dart';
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
      title: 'MVP Architecture Pattern',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: PostScreen(presenter: presenter),
    );
  }
}
