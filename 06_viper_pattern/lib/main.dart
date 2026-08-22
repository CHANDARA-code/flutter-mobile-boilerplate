import 'package:flutter/material.dart';
import 'interactor/post_interactor.dart';
import 'router/post_router.dart';

void main() {
  runApp(const ViperApp());
}

class ViperApp extends StatelessWidget {
  final PostDataSource? dataSource;

  const ViperApp({super.key, this.dataSource});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter VIPER Boilerplate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: PostRouter.createPostModule(dataSource: dataSource),
    );
  }
}
