import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'presentation/widgets/navigation.dart';

class Layout extends StatelessWidget {
  final Widget? child;

  const Layout({super.key, required this.child});

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/transaction')) return 1;
    if (location.startsWith('/budget')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.go('/add-form');
        },
        backgroundColor: Color(0xFF80CBC0),
        child: Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: CustomNavigationBar(currentIndex: currentIndex),
    );
  }
}
