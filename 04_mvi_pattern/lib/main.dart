import 'package:flutter/material.dart';
import 'mvi/post_store.dart';
import 'views/post_screen.dart';

void main() {
  runApp(const MviApp());
}

class MviApp extends StatelessWidget {
  final PostStore? store;

  const MviApp({super.key, this.store});

  @override
  Widget build(BuildContext context) {
    final effectiveStore = store ?? PostStore();
    return MaterialApp(
      title: 'Flutter MVI Boilerplate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: PostScreen(store: effectiveStore),
    );
  }
}
