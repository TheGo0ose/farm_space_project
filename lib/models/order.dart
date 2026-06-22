import 'cart_item.dart';

class Order {
  final String id;
  final String userEmail;
  final List<CartItem> items;
  final double total;
  final DateTime date;
  String status;
  String deliveryAddress;

  Order({
    required this.id,
    required this.userEmail,
    required this.items,
    required this.total,
    required this.date,
    required this.status,
    required this.deliveryAddress,
  });
}
