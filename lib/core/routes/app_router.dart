import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:product_dashboard/core/utils/secure_storage.dart'; // CORRECT
import 'package:product_dashboard/features/product/presentation/pages/login_page.dart';
import 'package:product_dashboard/features/product/presentation/pages/product_list_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isLoggedIn = await SecureStorage.read('is_logged_in') == 'true';
      final isLoginRoute = state.uri.path == '/login';

      if (!isLoggedIn && !isLoginRoute) {
        return '/login';
      }
      if (isLoggedIn && isLoginRoute) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ProductListPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/products/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return Scaffold(
            body: Center(
              child: Text(
                'Product ID: $id',
                style: const TextStyle(fontSize: 24),
              ),
            ),
          );
        },
      ),
    ],
  );
}