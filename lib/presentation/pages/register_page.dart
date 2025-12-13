import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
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
      context.go('/login');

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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final cardWidth = screenWidth > 600 ? 400.0 : screenWidth * 0.85;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFBF8EF),
              const Color(0xFFE8F5E9),
              const Color(0xFFB2DFDB),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                width: cardWidth,
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth > 600 ? 40 : 28,
                  vertical: screenWidth > 600 ? 48 : 36,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF80CBC4), const Color(0xFF4DB6AC)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(60),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo/Icon
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(50),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Title
                    Text(
                      "Cashi",
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(
                            color: Colors.black.withAlpha(50),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Buat Akun Baru",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withAlpha(220),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Form Fields
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomInputField(
                          labelText: "Fullname",
                          controller: _fullnameController,
                          hintText: "Rio Ireng",
                        ),
                        const SizedBox(height: 18),
                        CustomInputField(
                          labelText: "Email",
                          controller: _emailController,
                          hintText: 'example@gmail.com',
                        ),
                        const SizedBox(height: 18),
                        CustomInputField(
                          labelText: 'Password',
                          controller: _passwordController,
                          hintText: "Enter your password",
                          obscureText: true,
                        ),
                        const SizedBox(height: 18),
                        CustomInputField(
                          labelText: "Confirm Password",
                          controller: _confirmPasswordController,
                          hintText: "Re-enter your password",
                          obscureText: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),
                    // Register Button
                    _loading
                        ? const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB4EBE6),
                                foregroundColor: Colors.black87,
                                elevation: 8,
                                shadowColor: Colors.black.withAlpha(80),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                "Register",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 24),
                    // Login Link
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: "Sudah punya akun? ",
                        style: TextStyle(
                          color: Colors.white.withAlpha(220),
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: "Login Sekarang",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                context.push('/login');
                              },
                          ),
                        ],
                      ),
                    ),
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
