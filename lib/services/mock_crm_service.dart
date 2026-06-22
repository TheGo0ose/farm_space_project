import 'package:flutter/foundation.dart';
import '../models/fruit.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/user.dart';
import 'fruit_api_service.dart';

class MockCrmService extends ChangeNotifier {
  static final MockCrmService _instance = MockCrmService._internal();
  factory MockCrmService() => _instance;
  MockCrmService._internal() {
    _initDefaultFruits();
  }

  static const double deliveryCost = 150.0;

  User? currentUser;
  List<Fruit> fruits = [];
  List<CartItem> cart = [];
  List<Order> orders = [];
  List<User> registeredUsers = [];

  double get cartCount => cart.fold(0.0, (sum, item) => sum + item.quantity);
  double get cartTotal => cart.fold(0.0, (sum, item) => sum + (item.fruit.price * item.quantity));
  double get orderTotal => cartTotal + deliveryCost;

  List<String> get categories {
    final cats = fruits.map((f) => f.category).toSet().toList();
    cats.sort();
    return cats;
  }

  void _initDefaultFruits() {
    fruits = [
      Fruit(
        id: 1,
        name: 'Яблоко',
        price: 89.90,
        imageUrl: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6fac6?auto=format&fit=crop&w=500&q=60',
        category: 'Фрукты',
        barcode: '4601234560001',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 2,
        name: 'Банан',
        price: 74.50,
        imageUrl: 'https://images.unsplash.com/photo-1571501478200-b033805f40c5?auto=format&fit=crop&w=500&q=60',
        category: 'Экзотика',
        barcode: '4601234560002',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 3,
        name: 'Апельсин',
        price: 119.00,
        imageUrl: 'https://images.unsplash.com/photo-1547514701-42782101795e?auto=format&fit=crop&w=500&q=60',
        category: 'Цитрусовые',
        barcode: '4601234560003',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 4,
        name: 'Клубника',
        price: 349.00,
        imageUrl: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=500&q=60',
        category: 'Ягоды',
        barcode: '4601234560004',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 5,
        name: 'Арбуз',
        price: 39.90,
        imageUrl: 'https://images.unsplash.com/photo-1589984662646-e7b2e4962f18?auto=format&fit=crop&w=500&q=60',
        category: 'Ягоды',
        barcode: '4601234560005',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 6,
        name: 'Ананас',
        price: 189.00,
        imageUrl: 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=500&q=60',
        category: 'Экзотика',
        barcode: '4601234560006',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 7,
        name: 'Манго',
        price: 249.00,
        imageUrl: 'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=500&q=60',
        category: 'Экзотика',
        barcode: '4601234560007',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 8,
        name: 'Киви',
        price: 159.00,
        imageUrl: 'https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=500&q=60',
        category: 'Экзотика',
        barcode: '4601234560008',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 9,
        name: 'Лимон',
        price: 99.00,
        imageUrl: 'https://images.unsplash.com/photo-1590502593747-42a996133562?auto=format&fit=crop&w=500&q=60',
        category: 'Цитрусовые',
        barcode: '4601234560009',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 10,
        name: 'Грейпфрут',
        price: 129.00,
        imageUrl: 'https://images.unsplash.com/photo-1577234286642-fc512a5f8f11?auto=format&fit=crop&w=500&q=60',
        category: 'Цитрусовые',
        barcode: '4601234560010',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 11,
        name: 'Гранат',
        price: 199.00,
        imageUrl: 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=500&q=60',
        category: 'Фрукты',
        barcode: '4601234560011',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 12,
        name: 'Груша',
        price: 109.00,
        imageUrl: 'https://images.unsplash.com/photo-1514756331096-242fdeb70d4a?auto=format&fit=crop&w=500&q=60',
        category: 'Фрукты',
        barcode: '4601234560012',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 13,
        name: 'Персик',
        price: 179.00,
        imageUrl: 'https://images.unsplash.com/photo-1629226182927-35edf850db90?auto=format&fit=crop&w=500&q=60',
        category: 'Фрукты',
        barcode: '4601234560013',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 14,
        name: 'Слива',
        price: 139.00,
        imageUrl: 'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?auto=format&fit=crop&w=500&q=60',
        category: 'Фрукты',
        barcode: '4601234560014',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 15,
        name: 'Виноград',
        price: 229.00,
        imageUrl: 'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=500&q=60',
        category: 'Ягоды',
        barcode: '4601234560015',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 16,
        name: 'Дыня',
        price: 59.90,
        imageUrl: 'https://images.unsplash.com/photo-1571575173700-afb9492e6a50?auto=format&fit=crop&w=500&q=60',
        category: 'Ягоды',
        barcode: '4601234560016',
        stockQuantity: 50.0,
      ),
      Fruit(
        id: 17,
        name: 'Авокадо',
        price: 289.00,
        imageUrl: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=500&q=60',
        category: 'Экзотика',
        barcode: '4601234560017',
        stockQuantity: 50.0,
      ),
    ];
  }

  void setFruits(List<Fruit> newFruits) {
    fruits = newFruits;
    notifyListeners();
  }

  void login(User user) {
    final existingIndex = registeredUsers.indexWhere((u) => u.email == user.email);
    if (existingIndex >= 0) {
      currentUser = registeredUsers[existingIndex];
    } else {
      registeredUsers.add(user);
      currentUser = user;
    }
    notifyListeners();
  }

  void logout() {
    currentUser = null;
    cart.clear();
    notifyListeners();
  }

  void addToCart(Fruit fruit, double kg) {
    final index = cart.indexWhere((item) => item.fruit.id == fruit.id);
    if (index >= 0) {
      cart[index] = CartItem(fruit: fruit, quantity: cart[index].quantity + kg);
    } else {
      cart.add(CartItem(fruit: fruit, quantity: kg));
    }
    notifyListeners();
  }

  void removeFromCart(int fruitId) {
    cart.removeWhere((item) => item.fruit.id == fruitId);
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  String? validateStock() {
    for (final item in cart) {
      final fruit = fruits.firstWhere((f) => f.id == item.fruit.id);
      if (item.quantity > fruit.stockQuantity) {
        return '${fruit.name}: на складе ${fruit.stockQuantity.toStringAsFixed(1)} кг, в корзине ${item.quantity.toStringAsFixed(1)} кг';
      }
    }
    return null;
  }

  String? validateBalance() {
    if (currentUser == null) return 'Необходима авторизация';
    if (currentUser!.balance < orderTotal) {
      return 'Недостаточно средств. Баланс: ${currentUser!.balance.toStringAsFixed(2)} ₽, к оплате: ${orderTotal.toStringAsFixed(2)} ₽';
    }
    return null;
  }

  bool createOrder(String deliveryAddress) {
    if (currentUser == null) return false;
    final stockError = validateStock();
    if (stockError != null) return false;
    final balanceError = validateBalance();
    if (balanceError != null) return false;

    currentUser!.balance -= orderTotal;

    for (final item in cart) {
      final fruitIndex = fruits.indexWhere((f) => f.id == item.fruit.id);
      if (fruitIndex >= 0) {
        fruits[fruitIndex].stockQuantity -= item.quantity;
        if (fruits[fruitIndex].stockQuantity <= 0) {
          fruits[fruitIndex].stockQuantity = 0;
          fruits[fruitIndex].inStock = false;
        }
      }
    }

    final newOrder = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userEmail: currentUser!.email,
      items: List.from(cart),
      total: orderTotal,
      date: DateTime.now(),
      status: 'Новый',
      deliveryAddress: deliveryAddress,
    );
    orders.add(newOrder);
    clearCart();
    return true;
  }

  void topUpBalance(double amount) {
    if (currentUser == null) return;
    currentUser!.balance += amount;
    notifyListeners();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      orders[index].status = newStatus;
      notifyListeners();
    }
  }

  void updateOrderAddress(String orderId, String newAddress) {
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      orders[index].deliveryAddress = newAddress;
      notifyListeners();
    }
  }

  void updateFruitPrice(int fruitId, double newPrice) {
    final index = fruits.indexWhere((f) => f.id == fruitId);
    if (index >= 0) {
      fruits[index].price = newPrice;
      notifyListeners();
    }
  }

  void toggleFruitStock(int fruitId) {
    final index = fruits.indexWhere((f) => f.id == fruitId);
    if (index >= 0) {
      fruits[index].inStock = !fruits[index].inStock;
      notifyListeners();
    }
  }

  void addStockQuantity(int fruitId, double kg) {
    final index = fruits.indexWhere((f) => f.id == fruitId);
    if (index >= 0) {
      fruits[index].stockQuantity += kg;
      if (fruits[index].stockQuantity > 0) {
        fruits[index].inStock = true;
      }
      notifyListeners();
    }
  }

  Fruit? findByBarcode(String barcode) {
    try {
      return fruits.firstWhere((f) => f.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  void addNewFruit(Fruit fruit) {
    fruits.add(fruit);
    notifyListeners();
  }

  int get nextFruitId {
    if (fruits.isEmpty) return 1;
    return fruits.map((f) => f.id).reduce((a, b) => a > b ? a : b) + 1;
  }

  void updateUserRole(String email, String newRole) {
    final index = registeredUsers.indexWhere((u) => u.email == email);
    if (index >= 0) {
      registeredUsers[index].role = newRole;
      notifyListeners();
    }
  }

  void toggleUserActive(String email) {
    final index = registeredUsers.indexWhere((u) => u.email == email);
    if (index >= 0) {
      registeredUsers[index].isActive = !registeredUsers[index].isActive;
      notifyListeners();
    }
  }

  List<Order> ordersForUser(String email) {
    return orders.where((o) => o.userEmail == email).toList();
  }

  double totalRevenueForUser(String email) {
    return ordersForUser(email).fold(0.0, (sum, o) => sum + o.total);
  }

  Future<void> loadPexelsImages() async {
    final names = fruits.map((f) => f.name).toList();
    final imagesMap = await FruitApiService.fetchAllImages(names);
    if (imagesMap.isNotEmpty) {
      for (var i = 0; i < fruits.length; i++) {
        final f = fruits[i];
        if (imagesMap.containsKey(f.name)) {
          fruits[i] = Fruit(
            id: f.id,
            name: f.name,
            price: f.price,
            imageUrl: imagesMap[f.name]!,
            category: f.category,
            barcode: f.barcode,
            stockQuantity: f.stockQuantity,
            inStock: f.inStock,
          );
        }
      }
      notifyListeners();
    }
  }
}
