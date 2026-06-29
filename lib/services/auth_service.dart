import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 🔐 REGISTER
  Future<AppUser?> register(
      String email, String password, String name, String phone) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      /// 👇 SET ADMIN LOGIC HERE
      String role = email == "admin@gmail.com" ? "admin" : "user";

      AppUser user = AppUser(
        uid: uid,
        name: name,
        email: email,
        phone: phone,
        role: role,
      );

      await _db.collection("users").doc(uid).set(user.toMap());

      return user;
    } catch (e) {
      print("Register Error: $e");
      return null;
    }
  }

  /// 🔑 LOGIN
  Future<AppUser?> login(String email, String password) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      final doc = await _db.collection("users").doc(uid).get();

      if (!doc.exists) return null;

      return AppUser.fromMap(doc.data()!, uid);
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  /// 🚪 LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// 🔄 GET CURRENT USER DATA
  Future<AppUser?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _db.collection("users").doc(user.uid).get();
    if (!doc.exists) return null;

    return AppUser.fromMap(doc.data()!, user.uid);
  }
}