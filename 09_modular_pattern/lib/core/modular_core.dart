import 'package:flutter/material.dart';

typedef RouteBuilder = Widget Function(BuildContext context, dynamic args);

/// Lightweight Service Locator / Dependency Injection Container for Modular Architecture
class ModularContainer {
  static final ModularContainer _instance = ModularContainer._internal();
  factory ModularContainer() => _instance;
  ModularContainer._internal();

  final Map<Type, dynamic> _singletons = {};
  final Map<Type, dynamic Function()> _factories = {};

  void registerSingleton<T>(T instance) {
    _singletons[T] = instance;
  }

  void registerFactory<T>(T Function() factory) {
    _factories[T] = factory;
  }

  T get<T>() {
    if (_singletons.containsKey(T)) {
      return _singletons[T] as T;
    }
    if (_factories.containsKey(T)) {
      return _factories[T]!() as T;
    }
    throw Exception('ModularContainer: Type $T not registered in DI container.');
  }

  bool isRegistered<T>() => _singletons.containsKey(T) || _factories.containsKey(T);
}

/// Dynamic Route Registry for Modular Architecture
class ModularRouter {
  static final ModularRouter _instance = ModularRouter._internal();
  factory ModularRouter() => _instance;
  ModularRouter._internal();

  final Map<String, RouteBuilder> _routes = {};

  void registerRoute(String path, RouteBuilder builder) {
    _routes[path] = builder;
  }

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = _routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(
        settings: settings,
        builder: (ctx) => builder(ctx, settings.arguments),
      );
    }
    return null;
  }

  static void navigateTo(BuildContext context, String path, {dynamic args}) {
    Navigator.pushNamed(context, path, arguments: args);
  }

  static void navigateAndReplace(BuildContext context, String path, {dynamic args}) {
    Navigator.pushReplacementNamed(context, path, arguments: args);
  }
}

/// Base Module Class: Every Feature Module implements this
abstract class AppModuleContract {
  /// Register dependencies (Services, Repositories, Blocs) in the DI container
  void registerDependencies(ModularContainer container);

  /// Register module routes with the dynamic router
  void registerRoutes(ModularRouter router);
}

