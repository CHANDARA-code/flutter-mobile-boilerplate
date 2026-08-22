import 'package:flutter/material.dart';
import '../../core/modular_core.dart';
import '../auth/auth_module.dart';

// --- Profile Screen ---
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = ModularContainer().get<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile Module')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 48,
              child: Icon(Icons.person, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              authService.currentUserEmail ?? 'Guest User',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Chip(label: Text('Enterprise Modular Squad Lead')),
            const Divider(height: 40),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Module Isolation Status'),
              subtitle: const Text('All 3 feature modules decoupled via DI & Dynamic Router'),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_customize),
              title: const Text('Loaded Modules'),
              subtitle: const Text('AuthModule, PostsModule, ProfileModule'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Profile Module Definition ---
class ProfileModule implements AppModuleContract {
  @override
  void registerDependencies(ModularContainer container) {
    // No specific isolated services needed for simple profile demo
  }

  @override
  void registerRoutes(ModularRouter router) {
    router.registerRoute('/profile', (context, args) => const ProfileScreen());
  }
}

