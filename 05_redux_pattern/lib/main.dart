import 'package:flutter/material.dart';
import 'redux/app_state.dart';
import 'redux/middleware.dart';
import 'redux/reducers.dart';
import 'redux/store.dart';
import 'views/post_screen.dart';

void main() {
  final store = Store<AppState>(
    reducer: appReducer,
    initialState: AppState.initial(),
    middleware: [createPostsMiddleware()],
  );
  runApp(ReduxApp(store: store));
}

class ReduxApp extends StatelessWidget {
  final Store<AppState> store;

  const ReduxApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Redux Boilerplate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: PostScreen(store: store),
    );
  }
}
