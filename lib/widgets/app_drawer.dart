import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/mock_crm_service.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/client_catalog_screen.dart';
import '../screens/user_orders_screen.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/user_profile_screen.dart';
import '../screens/support_chat_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Widget build(BuildContext context) {
    final crm = MockCrmService();
    final authService = AuthService();
    final user = crm.currentUser;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            accountName: Text(
              user?.role == 'admin'
                  ? 'Администратор'
                  : (user != null ? 'Клиент' : 'Гость'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(user?.email ?? 'Не авторизован'),
            otherAccountsPictures: (user != null && user.role != 'guest')
                ? [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${user.balance.toStringAsFixed(0)} ₽',
                        style: const TextStyle(
                          color: Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ]
                : null,
            currentAccountPicture: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              padding: const EdgeInsets.all(4),
              child: ClipOval(
                child: Lottie.asset(
                  'assets/animations/splash.json',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.storefront_rounded, color: Color(0xFF2E7D32)),
                  title: const Text('Каталог'),
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const ClientCatalogScreen()),
                    );
                  },
                ),
                if (user == null)
                  ListTile(
                    leading: const Icon(Icons.login_rounded, color: Color(0xFF1565C0)),
                    title: const Text('Войти/Регистрация'),
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                  ),
                if (user != null)
                  ListTile(
                    leading: const Icon(Icons.person_rounded, color: Color(0xFF1565C0)),
                    title: const Text('Мой профиль'),
                    onTap: () {
                      if (user.role == 'guest') {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: const Text('Требуется регистрация'),
                            content: const Text('Для этого действия необходима регистрация'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Закрыть'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await authService.logout();
                                  if (!context.mounted) return;
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                                  );
                                },
                                child: const Text('Перейти к авторизации'),
                              ),
                            ],
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const UserProfileScreen()),
                      );
                    },
                  ),
                if (user != null && user.role == 'user')
                  ListTile(
                    leading: const Icon(Icons.receipt_long_rounded, color: Color(0xFFE65100)),
                    title: const Text('Мои заказы'),
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const UserOrdersScreen()),
                      );
                    },
                  ),
                if (user != null && user.role == 'user')
                  ListTile(
                    leading: const Icon(Icons.support_agent_rounded, color: Color(0xFF00838F)),
                    title: const Text('Поддержка'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SupportChatScreen()),
                      );
                    },
                  ),
                if (user?.role == 'admin')
                  ListTile(
                    leading: const Icon(Icons.dashboard_rounded, color: Color(0xFF6A1B9A)),
                    title: const Text('Панель администратора'),
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                  ),
                if (user != null) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.exit_to_app_rounded, color: Colors.redAccent),
                    title: const Text('Выйти'),
                    onTap: () async {
                      await authService.logout();
                      if (!context.mounted) return;
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
