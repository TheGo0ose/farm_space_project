class User {
  final String email;
  String role;
  bool isActive;
  double balance;

  User({
    required this.email,
    required this.role,
    this.isActive = true,
    this.balance = 0.0,
  });
}
