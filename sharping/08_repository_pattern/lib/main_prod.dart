import 'app.dart';
import 'bootstrap.dart';
import 'core/env/env_prod.dart';
import 'core/flavors/flavor_config.dart';

void main() async {
  await bootstrap(
    () => const RepositoryApp(),
    flavor: AppFlavor.prod,
    env: const EnvProd(),
  );
}
