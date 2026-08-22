import 'app.dart';
import 'bootstrap.dart';
import 'core/env/env_uat.dart';
import 'core/flavors/flavor_config.dart';

void main() async {
  await bootstrap(
    () => const RepositoryApp(),
    flavor: AppFlavor.uat,
    env: const EnvUat(),
  );
}
