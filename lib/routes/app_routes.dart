import '../data/models/user_model.dart';
import 'package:go_router/go_router.dart';
import '../presentation/pages/login_page.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/register_page.dart';
import '../presentation/pages/add_transation_page.dart';
import '../presentation/pages/budget_page.dart';
import '../presentation/pages/profile_page.dart';
import '../presentation/pages/transaction_page.dart';
import '../presentation/pages/transaction_detail_page.dart';
import '../presentation/pages/budget_detail_page.dart';
import '../presentation/pages/add_budget_page.dart';
import '../presentation/pages/category_list_page.dart';
import '../presentation/pages/category_detail_page.dart';
import '../presentation/pages/add_category_page.dart';
import '../presentation/pages/edit_category_page.dart';
import '../layout.dart';

class AppRoutes {
  static GoRouter router(String initialLocation) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),

        ShellRoute(
          builder: (context, state, child) {
            return Layout(child: child);
          },
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) {
                final user = state.extra as UserModel?;
                return HomePage(user: user);
              },
            ),
            GoRoute(
              path: '/addTransaction',
              builder: (context, state) => const AddTransactionPage(),
            ),
            GoRoute(
              path: '/addBudget',
              builder: (context, state) => const AddBudgetPage(),
            ),
            GoRoute(
              path: '/budgets',
              builder: (context, state) => const BudgetPage(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfilePage(),
            ),
            GoRoute(
              path: '/category',
              builder: (context, state) => const CategoryListPage(),
            ),
            GoRoute(
              path: '/category/:id',
              builder: (context, state) => const CategoryDetailPage(),
            ),
            GoRoute(
              path: '/addCategory',
              builder: (context, state) => const AddCategoryPage(),
            ),
            GoRoute(
              path: '/editCategory/:id',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return EditCategoryPage(categoryId: id);
              },
            ),
            GoRoute(
              path: '/transactions',
              builder: (context, state) => const TransactionPage(),
            ),
            GoRoute(
              path: "/transaction/:id",
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return TransactionDetailPage(transactionId: id);
              },
            ),
            GoRoute(
              path: "/budget/:id",
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return BudgetDetailPage(budgetId: id);
              },
            ),
          ],
        ),
      ],
    );
  }
}
