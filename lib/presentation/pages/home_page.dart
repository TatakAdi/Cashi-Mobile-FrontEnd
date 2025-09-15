import 'package:flutter/material.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/api/auth.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AuthRepository _authRepository;
  UserModel? _user;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final storage = StorageService();
    final client = NetworkClient(storage);
    final api = AuthApi(client);
    _authRepository = AuthRepository(api: api, storage: storage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUser();
    });
  }

  Future<void> _loadUser() async {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is UserModel) {
      setState(() {
        _user = args;
        _loading = false;
      });
    } else {
      try {
        final fetchedUser = await _authRepository.getUser();
        setState(() {
          _user = fetchedUser;
          _loading = false;
        });
      } catch (e) {
        setState(() {
          _errorMessage = e.toString();
          _loading = false;
        });
        Navigator.pushReplacementNamed(context, "/login");
      }
    }
  }

  Future<void> _logout() async {
    await _authRepository.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, "/login");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('HomePage')),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : _errorMessage != null
            ? Text(
                "Error: $_errorMessage ",
                style: TextStyle(color: Colors.red),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Selama datang ${_user?.name ?? "user"}!",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Email: ${_user?.email ?? '-'}",
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(onPressed: _logout, child: Text("Logout")),
                ],
              ),
      ),
    );
  }
}
