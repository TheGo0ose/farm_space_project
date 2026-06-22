import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/mock_crm_service.dart';

class UserDetailScreen extends StatefulWidget {
  final User user;
  const UserDetailScreen({super.key, required this.user});

  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final MockCrmService _crmService = MockCrmService();

  void initState() {
    super.initState();
    _crmService.addListener(_onCrmChange);
  }

  void dispose() {
    _crmService.removeListener(_onCrmChange);
    super.dispose();
  }

  void _onCrmChange() {
    if (mounted) setState(() {});
  }

  Widget build(BuildContext context) {
    final userOrders = _crmService.ordersForUser(widget.user.email);
    final totalRevenue = _crmService.totalRevenueForUser(widget.user.email);
    final currentUser = _crmService.registeredUsers.firstWhere((u) => u.email == widget.user.email);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карточка клиента'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Text(
                      currentUser.email[0].toUpperCase(),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    currentUser.email,
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildBadge(
                        currentUser.role == 'admin' ? 'Администратор' : 'Пользователь',
                        currentUser.role == 'admin' ? Colors.purple : Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      _buildBadge(
                        currentUser.isActive ? 'Активен' : 'Заблокирован',
                        currentUser.isActive ? Colors.green.shade800 : Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
                      ),
                      child: Column(
                        children: [
                          const Text('Заказов', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('${userOrders.length}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
                      ),
                      child: Column(
                        children: [
                          const Text('Выручка', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${totalRevenue.toStringAsFixed(0)} ₽',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
                      ),
                      child: Column(
                        children: [
                          const Text('Баланс', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${currentUser.balance.toStringAsFixed(0)} ₽',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(currentUser.role == 'admin' ? 'Сделать User' : 'Сделать Admin'),
                      onPressed: () {
                        _crmService.updateUserRole(
                          currentUser.email,
                          currentUser.role == 'admin' ? 'user' : 'admin',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(currentUser.isActive ? Icons.block : Icons.check_circle),
                      label: Text(currentUser.isActive ? 'Заблокировать' : 'Разблокировать'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: currentUser.isActive ? Colors.red : Colors.green,
                      ),
                      onPressed: () {
                        _crmService.toggleUserActive(currentUser.email);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'История покупок',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (userOrders.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Заказов пока нет', style: TextStyle(color: Colors.grey.shade500)),
              )
            else
              ...userOrders.map((order) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)],
                    ),
                    child: ExpansionTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      title: Text(
                        '${order.date.day}.${order.date.month.toString().padLeft(2, '0')}.${order.date.year}  •  ${order.total.toStringAsFixed(2)} ₽',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('Статус: ${order.status}'),
                      children: order.items.map((item) => ListTile(
                            dense: true,
                            title: Text(item.fruit.name),
                            trailing: Text('${item.quantity.toStringAsFixed(1)} кг'),
                          )).toList(),
                    ),
                  )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
