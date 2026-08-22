import 'package:flutter/material.dart';
import 'app_module.dart';
import 'core/modular_core.dart';

void main() {
  // 1. Initialize DI Container and Router
  final container = ModularContainer();
  final router = ModularRouter();

  // 2. Bootstrap all Feature Modules
  final appModule = AppModule();
  appModule.initialize(container, router);

  runApp(ModularApp(router: router));
}

class ModularApp extends StatelessWidget {
  final ModularRouter router;

  const ModularApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Modular Architecture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan),
        useMaterial3: true,
      ),
      initialRoute: '/auth/login',
      onGenerateRoute: router.onGenerateRoute,
    );
  }
}

