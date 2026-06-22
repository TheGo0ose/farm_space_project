import 'package:flutter/material.dart';
import '../models/fruit.dart';
import '../services/mock_crm_service.dart';
import '../widgets/app_drawer.dart';
import 'barcode_scanner_screen.dart';
import 'user_detail_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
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

  void _showPriceEditDialog(int fruitId, double currentPrice) {
    final controller = TextEditingController(text: currentPrice.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Изменить цену'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Новая цена (₽/кг)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
            onPressed: () {
              final newPrice = double.tryParse(controller.text);
              if (newPrice != null) _crmService.updateFruitPrice(fruitId, newPrice);
              Navigator.of(ctx).pop();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showOrderEditDialog(String orderId, String currentStatus, String currentAddress) {
    final statuses = ['Новый', 'В сборке', 'Доставлен'];
    final addressCtrl = TextEditingController(text: currentAddress);
    String selectedStatus = currentStatus;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Редактирование заказа'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Статус:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...statuses.map((status) => RadioListTile<String>(
                      title: Text(status),
                      value: status,
                      groupValue: selectedStatus,
                      activeColor: const Color(0xFF2E7D32),
                      dense: true,
                      onChanged: (value) {
                        if (value != null) setDialogState(() { selectedStatus = value; });
                      },
                    )),
                const SizedBox(height: 12),
                const Text('Адрес доставки:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: addressCtrl,
                  decoration: InputDecoration(
                    hintText: 'Адрес',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Отмена')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
              onPressed: () {
                _crmService.updateOrderStatus(orderId, selectedStatus);
                if (addressCtrl.text.trim().isNotEmpty) {
                  _crmService.updateOrderAddress(orderId, addressCtrl.text.trim());
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _scanBarcode() async {
    final scannedCode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (scannedCode == null || !mounted) return;

    final existingFruit = _crmService.findByBarcode(scannedCode);
    if (existingFruit != null) {
      _showAddStockDialog(existingFruit);
    } else {
      _showNewFruitDialog(scannedCode);
    }
  }

  void _showAddStockDialog(Fruit fruit) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Пополнение: ${fruit.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Текущий остаток: ${fruit.stockQuantity.toStringAsFixed(1)} кг',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Количество (кг)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
            onPressed: () {
              final kg = double.tryParse(controller.text);
              if (kg != null && kg > 0) _crmService.addStockQuantity(fruit.id, kg);
              Navigator.of(ctx).pop();
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  void _showNewFruitDialog(String barcode) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    String category = 'Прочее';
    final categories = ['Фрукты', 'Цитрусовые', 'Экзотика', 'Ягоды', 'Прочее'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Новый товар'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Штрих-код: $barcode', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Название',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Цена (₽/кг)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: InputDecoration(
                    labelText: 'Категория',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() { category = val; });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Начальное количество (кг)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Отмена')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
              onPressed: () {
                final price = double.tryParse(priceCtrl.text);
                final qty = double.tryParse(qtyCtrl.text);
                if (nameCtrl.text.isNotEmpty && price != null && qty != null) {
                  _crmService.addNewFruit(Fruit(
                    id: _crmService.nextFruitId,
                    name: nameCtrl.text,
                    price: price,
                    imageUrl: 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?auto=format&fit=crop&w=500&q=60',
                    category: category,
                    barcode: barcode,
                    stockQuantity: qty,
                  ));
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Создать'),
            ),
          ],
        ),
      ),
    );
  }

  void _showManualAddStockDialog() {
    if (_crmService.fruits.isEmpty) return;
    Fruit selectedFruit = _crmService.fruits.first;
    final qtyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Пополнить склад вручную'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Fruit>(
                value: selectedFruit,
                decoration: InputDecoration(
                  labelText: 'Товар',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _crmService.fruits.map((f) =>
                    DropdownMenuItem(value: f, child: Text(f.name))).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() { selectedFruit = val; });
                },
              ),
              const SizedBox(height: 8),
              Text('Текущий остаток: ${selectedFruit.stockQuantity.toStringAsFixed(1)} кг',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 12),
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Количество (кг)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Отмена')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
              onPressed: () {
                final kg = double.tryParse(qtyCtrl.text);
                if (kg != null && kg > 0) _crmService.addStockQuantity(selectedFruit.id, kg);
                Navigator.of(ctx).pop();
              },
              child: const Text('Добавить'),
            ),
          ],
        ),
      ),
    );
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
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Панель администратора'),
          backgroundColor: const Color(0xFF2E7D32),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(icon: Icon(Icons.inventory_2), text: 'Товары'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Заказы'),
              Tab(icon: Icon(Icons.warehouse), text: 'Склад'),
              Tab(icon: Icon(Icons.people), text: 'Клиенты'),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        body: TabBarView(
          children: [
            _buildProductsTab(),
            _buildOrdersTab(),
            _buildStockTab(),
            _buildClientsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _crmService.fruits.length,
      itemBuilder: (context, index) {
        final fruit = _crmService.fruits[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: SizedBox(
              width: 50.0,
              height: 50.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(fruit.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
              ),
            ),
            title: Text(fruit.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${fruit.price.toStringAsFixed(2)} ₽/кг  •  ${fruit.category}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: fruit.inStock,
                  activeColor: const Color(0xFF2E7D32),
                  onChanged: (_) => _crmService.toggleFruitStock(fruit.id),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF2E7D32)),
                  onPressed: () => _showPriceEditDialog(fruit.id, fruit.price),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrdersTab() {
    final orders = _crmService.orders;
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('Заказов пока нет', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showOrderEditDialog(order.id, order.status, order.deliveryAddress),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${order.id.substring(order.id.length - 6)}  •  ${order.userEmail}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Container(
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
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${order.date.day}.${order.date.month.toString().padLeft(2, '0')}.${order.date.year}  •  ${order.total.toStringAsFixed(2)} ₽',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          order.deliveryAddress.isNotEmpty ? order.deliveryAddress : 'Адрес не указан',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStockTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Пополнение (Скан)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _scanBarcode,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_box),
                  label: const Text('Вручную'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _showManualAddStockDialog,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _crmService.fruits.length,
            itemBuilder: (context, index) {
              final fruit = _crmService.fruits[index];
              final isLow = fruit.stockQuantity < 10;
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: isLow ? Border.all(color: Colors.red.shade200) : null,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  leading: SizedBox(
                    width: 50.0,
                    height: 50.0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(fruit.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                    ),
                  ),
                  title: Text(fruit.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Штрих-код: ${fruit.barcode}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${fruit.stockQuantity.toStringAsFixed(1)} кг',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isLow ? Colors.red : const Color(0xFF2E7D32),
                        ),
                      ),
                      if (isLow)
                        const Text('Мало!', style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildClientsTab() {
    final users = _crmService.registeredUsers;
    if (users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('Клиентов пока нет', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final orderCount = _crmService.ordersForUser(user.email).length;
        final revenue = _crmService.totalRevenueForUser(user.email);
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: user.isActive ? const Color(0xFF2E7D32) : Colors.grey,
              child: Text(
                user.email[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(user.email, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(
              '${user.role == 'admin' ? 'Админ' : 'Клиент'}  •  Заказов: $orderCount  •  ${revenue.toStringAsFixed(0)} ₽',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: user.isActive ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
              );
            },
          ),
        );
      },
    );
  }
}
