import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/settings.dart';

class SettingsProvider with ChangeNotifier {
  BakerySettings? _settings;
  bool _isLoading = false;

  BakerySettings get settings => _settings ?? BakerySettings();
  bool get isLoading => _isLoading;

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  DocumentReference? get _settingsRef {
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('main');
  }

  SettingsProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _init();
      } else {
        _settings = BakerySettings();
        notifyListeners();
      }
    });
  }

  Future<void> _init() async {
    if (_settingsRef == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final doc = await _settingsRef!.get();
      if (doc.exists) {
        _settings = BakerySettings.fromJson(doc.data() as Map<String, dynamic>);
      } else {
        _settings = BakerySettings();
        await _settingsRef!.set(_settings!.toJson());
      }
    } catch (e) {
      debugPrint("Error loading settings: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSettings(BakerySettings newSettings) async {
    if (_settingsRef == null) return;
    try {
      await _settingsRef!.set(newSettings.toJson());
      _settings = newSettings;
      notifyListeners();
    } catch (e) {
      debugPrint("Error updating settings: $e");
    }
  }
}
