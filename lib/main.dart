import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import './core/services/storage.service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final token = await storage.getToken();

  runApp(MyApp(initialRoute: token != null ? '/home' : '/login'));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cashi',
      initialRoute: initialRoute,
      routes: AppRoutes.routes,
    );
  }
}
