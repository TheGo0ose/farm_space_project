import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as app_user;
import 'mock_crm_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentFirebaseUser => _firebaseAuth.currentUser;

  bool get isGuest => _firebaseAuth.currentUser?.isAnonymous ?? false;

  Future<app_user.User> login(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final role = await getUserRole(uid);
    final balance = await _getUserBalance(uid);
    final user = app_user.User(
      email: email,
      role: role,
      balance: balance,
    );
    MockCrmService().login(user);
    return user;
  }

  Future<app_user.User> register(String email, String password) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    await _firestore.collection('users').doc(uid).set({
      'email': email,
      'role': 'user',
      'balance': 0.0,
    });
    final user = app_user.User(
      email: email,
      role: 'user',
      balance: 0.0,
    );
    MockCrmService().login(user);
    return user;
  }

  Future<app_user.User> signInGuest() async {
    final credential = await _firebaseAuth.signInAnonymously();
    final uid = credential.user!.uid;
    await _firestore.collection('users').doc(uid).set({
      'email': 'guest_$uid',
      'role': 'guest',
      'balance': 0.0,
    });
    final user = app_user.User(
      email: 'guest_$uid',
      role: 'guest',
      balance: 0.0,
    );
    MockCrmService().login(user);
    return user;
  }

  Future<String> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return doc.data()!['role'] ?? 'user';
    }
    return 'user';
  }

  Future<double> _getUserBalance(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      final val = doc.data()!['balance'];
      if (val is num) return val.toDouble();
    }
    return 0.0;
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    MockCrmService().logout();
  }

  String getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Пользователь с таким email не найден';
      case 'wrong-password':
        return 'Неверный пароль';
      case 'email-already-in-use':
        return 'Email уже зарегистрирован';
      case 'weak-password':
        return 'Слишком слабый пароль (минимум 6 символов)';
      case 'invalid-email':
        return 'Некорректный формат email';
      case 'too-many-requests':
        return 'Слишком много попыток. Попробуйте позже';
      case 'invalid-credential':
        return 'Неверный email или пароль';
      default:
        return 'Ошибка авторизации: ${e.message}';
    }
  }
}
