import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _user = _auth.currentUser;

    _auth.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  //  PASSWORD HASH FUNCTION
  String hashPassword(String password) {
    final bytes = utf8.encode(password);

    final hashedPassword = sha256.convert(bytes);

    return hashedPassword.toString();
  }

  // ================= SIGN UP =================
  Future<String?> signUp(
    String name,
    String email,
    String password,
    String role,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      //  Firebase Authentication
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;

      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return "User creation failed";
      }

      //  HASH PASSWORD
      String hashedPassword = hashPassword(password);

      //  SAVE DATA IN FIRESTORE
      await _firestore.collection("users").doc(user.uid).set({
        "uid": user.uid,
        "name": name,
        "email": email,
        "role": role,

        // ENCRYPTED/HASHED PASSWORD
        "hashedPassword": hashedPassword,

        "session": "",
        "section": "",
        "createdAt": Timestamp.now(),
      });

      _user = user;

      _isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();

      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return e.toString();
    }
  }

  // ================= SIGN IN =================
  Future<String?> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = result.user;

      _isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();

      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return e.toString();
    }
  }

  // ================= CHANGE PASSWORD =================
  Future<String?> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      User? user = _auth.currentUser;

      if (user == null || user.email == null) {
        _isLoading = false;
        notifyListeners();

        return "User not logged in";
      }

      //  RE-AUTHENTICATE
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);

      //  UPDATE FIREBASE AUTH PASSWORD
      await user.updatePassword(newPassword);

      // UPDATE HASHED PASSWORD IN FIRESTORE
      String newHashedPassword = hashPassword(newPassword);

      await _firestore.collection("users").doc(user.uid).update({
        "hashedPassword": newHashedPassword,
      });

      _isLoading = false;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();

      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return e.toString();
    }
  }

  // ================= GET USER ROLE =================
  Future<String?> getUserRole() async {
    if (_user == null) return null;

    final doc = await _firestore
        .collection("users")
        .doc(_user!.uid)
        .get();

    if (!doc.exists) return null;

    return doc.data()?["role"];
  }

  // ================= LOGOUT =================
  Future<void> signOut() async {
    await _auth.signOut();

    _user = null;

    notifyListeners();
  }
}