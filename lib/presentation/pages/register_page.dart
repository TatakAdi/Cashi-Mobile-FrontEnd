import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../../data/repository/auth_repository.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';
import '../../data/api/auth.dart';
import '../../presentation/widgets/custom_input_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _fullnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late AuthRepository _authRepository;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final storage = StorageService();
    final client = NetworkClient(storage);
    final api = AuthApi(client);
    _authRepository = AuthRepository(api: api, storage: storage);
  }

  Future<void> _register() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Password tidak sama, coba lagi")));
      return;
    }

    setState(() {
      _loading = true;
    });
    try {
      final user = await _authRepository.register(
        _fullnameController.text,
        _emailController.text,
        _passwordController.text,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, "/login");

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(user)));
    } catch (er) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Login Gagal : $er")));
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8EF),
      body: Center(
        child: Container(
          width: 275.73,
          height: 630.26,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF80CBC4),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text("Cashi", style: TextStyle(fontSize: 32)),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomInputField(
                    labelText: "Fullname",
                    controller: _fullnameController,
                    hintText: "Rio Ireng",
                  ),

                  const SizedBox(height: 16),

                  CustomInputField(
                    labelText: "Email",
                    controller: _emailController,
                    hintText: 'example@gmail.com',
                  ),

                  const SizedBox(height: 16),
                  CustomInputField(
                    labelText: 'Password',
                    controller: _passwordController,
                    hintText: "Enter your password",
                    obscureText: true,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    labelText: "Confirm Password",
                    controller: _confirmPasswordController,
                    hintText: "Re-enter your password",
                    obscureText: true,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFB4EBE6),
                        minimumSize: const Size(200, 50),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      child: const Text(
                        "Register",
                        style: TextStyle(fontSize: 36, color: Colors.black),
                      ),
                    ),
              SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  text: "Sudah punya akun? ",
                  style: TextStyle(color: Colors.black, fontSize: 16),
                  children: [
                    TextSpan(
                      text: "Login",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamed(context, "/login");
                        },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
