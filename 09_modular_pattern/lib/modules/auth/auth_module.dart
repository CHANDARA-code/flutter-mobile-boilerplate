import 'package:flutter/material.dart';
import '../../core/modular_core.dart';

// --- Auth Service & State ---
class AuthService extends ChangeNotifier {
  String? currentUserEmail;
  bool get isAuthenticated => currentUserEmail != null;

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    currentUserEmail = email.isEmpty ? 'developer@flutter.dev' : email;
    notifyListeners();
    return true;
  }

  void logout() {
    currentUserEmail = null;
    notifyListeners();
  }
}

// --- Auth Screen ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'developer@flutter.dev');
  final _passController = TextEditingController(text: 'password123');
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final authService = ModularContainer().get<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Auth Module (Login)')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.lock_person, size: 72, color: Colors.blueAccent),
            const SizedBox(height: 20),
            const Text(
              'Feature-as-a-Module Demo',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() => _loading = true);
                      await authService.login(_emailController.text, _passController.text);
                      if (mounted) {
                        ModularRouter.navigateAndReplace(context, '/posts/feed');
                      }
                    },
              child: _loading ? const CircularProgressIndicator() : const Text('Sign In to Feed Module'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Auth Module Definition ---
class AuthModule implements AppModuleContract {
  @override
  void registerDependencies(ModularContainer container) {
    container.registerSingleton<AuthService>(AuthService());
  }

  @override
  void registerRoutes(ModularRouter router) {
    router.registerRoute('/auth/login', (context, args) => const LoginScreen());
  }
}

