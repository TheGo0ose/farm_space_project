import 'package:flutter/material.dart';
import '../services/mock_crm_service.dart';
import '../widgets/app_drawer.dart';

class UserOrdersScreen extends StatefulWidget {
  const UserOrdersScreen({super.key});

  State<UserOrdersScreen> createState() => _UserOrdersScreenState();
}

class _UserOrdersScreenState extends State<UserOrdersScreen> {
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

  Color _statusColor(String status) {
    switch (status) {
      case 'Новый':
        return Colors.blue;
      case 'В сборке':
        return Colors.orange;
      case 'Доставлен':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget build(BuildContext context) {
    final myOrders = _crmService.ordersForUser(_crmService.currentUser?.email ?? '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заказы'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: const AppDrawer(),
      body: myOrders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('У вас пока нет заказов', style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: myOrders.length,
              itemBuilder: (context, index) {
                final order = myOrders[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: ExpansionTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    title: Text('Заказ #${order.id.substring(order.id.length - 6)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${order.date.day}.${order.date.month.toString().padLeft(2, '0')}.${order.date.year}  •  ${order.total.toStringAsFixed(2)} ₽',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor(order.status).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.status,
                        style: TextStyle(color: _statusColor(order.status), fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ),
                    children: [
                      ...order.items.map((item) => ListTile(
                            dense: true,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(item.fruit.imageUrl, width: 40, height: 40, fit: BoxFit.cover),
                            ),
                            title: Text(item.fruit.name),
                            trailing: Text('${item.quantity.toStringAsFixed(1)} кг × ${item.fruit.price.toStringAsFixed(2)} ₽'),
                          )),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
