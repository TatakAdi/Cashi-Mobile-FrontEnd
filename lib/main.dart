import 'package:cashi_finance_app/data/repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import './core/services/storage.service.dart';
import './core/services/network_client.dart';
import './data/api/auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final token = await storage.getToken();

  String initialLocation = '/login';

  if (token != null) {
    final client = NetworkClient(storage);
    final api = AuthApi(client);
    final authRepository = AuthRepository(api: api, storage: storage);

    try {
      await authRepository.getUser();
      initialLocation = '/home';
    } catch (e) {
      initialLocation = '/login';
    }
  }

  runApp(MyApp(initialLocation: initialLocation));
}

class MyApp extends StatelessWidget {
  final String initialLocation;
  const MyApp({super.key, required this.initialLocation});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cashi',
      routerConfig: AppRoutes.router(initialLocation),
      debugShowCheckedModeBanner: false,
    );
  }
}
