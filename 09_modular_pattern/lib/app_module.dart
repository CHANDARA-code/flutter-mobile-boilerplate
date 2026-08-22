import 'core/modular_core.dart';
import 'modules/auth/auth_module.dart';
import 'modules/posts/posts_module.dart';
import 'modules/profile/profile_module.dart';

/// Root Application Module that aggregates and initializes all Feature Modules
class AppModule {
  final List<AppModuleContract> _modules = [
    AuthModule(),
    PostsModule(),
    ProfileModule(),
  ];

  List<AppModuleContract> get modules => List.unmodifiable(_modules);

  void initialize(ModularContainer container, ModularRouter router) {
    for (final module in _modules) {
      module.registerDependencies(container);
      module.registerRoutes(router);
    }
  }
}
