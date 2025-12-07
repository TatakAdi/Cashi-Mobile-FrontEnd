import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'presentation/widgets/navigation.dart';

class Layout extends StatelessWidget {
  final Widget? child;

  const Layout({super.key, required this.child});

  int? _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/transactions')) return 1;
    if (location.startsWith('/budgets')) return 2;
    if (location.startsWith('/profile')) return 3;
    if (location == '/' || location.startsWith('/home')) return 0;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: CustomNavigationBar(
        currentIndex: currentIndex ?? -1,
      ),
    );
  }
}
