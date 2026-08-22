import 'app.dart';
import 'bootstrap.dart';
import 'core/env/app_env.dart';
import 'core/flavors/flavor_config.dart';

/// Universal entrypoint.
/// Resolves compile-time `--dart-define=FLAVOR=prod/uat/dev` or safely falls back to `dev`.
void main() async {
  const flavorArg = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  final flavor = AppFlavor.fromString(flavorArg);
  final env = AppEnv.forFlavor(flavor);

  await bootstrap(
    () => const RepositoryApp(),
    flavor: flavor,
    env: env,
  );
}
