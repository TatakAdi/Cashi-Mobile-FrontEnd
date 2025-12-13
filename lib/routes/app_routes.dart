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
import '../presentation/pages/edit_transaction_page.dart';
import '../presentation/pages/budget_detail_page.dart';
import '../presentation/pages/add_budget_page.dart';
import '../presentation/pages/edit_budget_page.dart';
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
              path: '/budgets',
              builder: (context, state) => const BudgetPage(),
              routes: [
                GoRoute(
                  path: '/add',
                  builder: (context, state) => const AddBudgetPage(),
                ),
                GoRoute(
                  path: "/:id",
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return BudgetDetailPage(budgetId: id);
                  },
                ),
                GoRoute(
                  path: "/:id/edit",
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return EditBudgetPage(budgetId: id);
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfilePage(),
            ),
            GoRoute(
              path: '/category',
              builder: (context, state) => const CategoryListPage(),
              routes: [
                GoRoute(
                  path: '/:id',
                  builder: (context, state) => const CategoryDetailPage(),
                ),
                GoRoute(
                  path: '/add',
                  builder: (context, state) => const AddCategoryPage(),
                ),
                GoRoute(
                  path: '/:id/edit',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return EditCategoryPage(categoryId: id);
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/transactions',
              builder: (context, state) => const TransactionPage(),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) => const AddTransactionPage(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return TransactionDetailPage(transactionId: id);
                  },
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) {
                        final id = int.parse(state.pathParameters['id']!);
                        return EditTransactionPage(transactionId: id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
