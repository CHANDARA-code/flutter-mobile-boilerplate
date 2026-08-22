import 'package:flutter/material.dart';
import 'core/flavors/flavor_banner.dart';
import 'core/flavors/flavor_config.dart';
import 'core/observability/observability_service.dart';

/// Root enterprise application widget.
class RepositoryApp extends StatelessWidget {
  final FlavorConfig? flavorConfig;
  final IObservabilityService? observabilityService;
  final Widget? home;

  const RepositoryApp({
    super.key,
    this.flavorConfig,
    this.observabilityService,
    this.home,
  });

  @override
  Widget build(BuildContext context) {
    final title = FlavorConfig.isInitialized
        ? FlavorConfig.appTitle
        : 'Repository Pattern Boilerplate';

    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      builder: FlavorBanner.builder(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: home ??
          Scaffold(
            appBar: AppBar(
              title: Text(title),
            ),
            body: const Center(
              child: Text(
                'Enterprise Repository Pattern App Initialized',
                style: TextStyle(fontSize: 16.0),
              ),
            ),
          ),
    );
  }
}
