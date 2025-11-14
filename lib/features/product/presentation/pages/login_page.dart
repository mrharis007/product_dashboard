// File: lib/features/auth/presentation/pages/login_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:product_dashboard/core/utils/secure_storage.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _mockLogin(BuildContext context) async {
    try {
      await SecureStorage.write('is_logged_in', 'true');
      await SecureStorage.write(
        'auth_token',
        'mock_jwt_eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9',
      );

      context.go('/');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged in successfully!'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    }
  }

  Future<void> _clearStorage(BuildContext context) async {
    try {
      await SecureStorage.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to clear storage: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.grey[800]!,
              Colors.grey[800]!, // Keeping original design
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 6,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.store,
                          size: 38,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Product Dashboard',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Sign in to continue',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),

                    const SizedBox(height: 32),

                    FilledButton.icon(
                      onPressed: () => _mockLogin(context),
                      icon: const Icon(Icons.login),
                      label: const Text('Login (Mock)'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.04, 1.04),
                          duration: 180.ms,
                          curve: Curves.easeInOut,
                        )
                        .then()
                        .scale(
                          begin: const Offset(1.04, 1.04),
                          end: const Offset(1, 1),
                          duration: 180.ms,
                          curve: Curves.easeInOut,
                        ),

                    const SizedBox(height: 16),

                    // Debug Logout Button (optional)
                    // OutlinedButton(
                    //   onPressed: () => _clearStorage(context),
                    //   style: OutlinedButton.styleFrom(
                    //     minimumSize: const Size(double.infinity, 48),
                    //     shape: RoundedRectangleBorder(
                    //       borderRadius: BorderRadius.circular(12),
                    //     ),
                    //   ),
                    //   child: const Text('Clear Login (Debug)'),
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
