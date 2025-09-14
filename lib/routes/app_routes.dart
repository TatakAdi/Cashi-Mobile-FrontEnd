import 'package:flutter/material.dart';
import '../presentation/pages/login_page.dart';
// import '../presentation/pages/home_page.dart';
import '../presentation/pages/register_page.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/login': (context) => const LoginPage(),
    '/register': (context) => const RegisterPage(),
    // '/home': (context) => const HomePage(),
  };
}
