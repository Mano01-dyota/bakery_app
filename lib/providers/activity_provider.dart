import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/activity.dart';
import 'package:uuid/uuid.dart';

class ActivityProvider with ChangeNotifier {
  List<AppActivity> _activities = [];
  bool _isLoading = false;

  List<AppActivity> get activities => _activities;
  bool get isLoading => _isLoading;

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  
  CollectionReference? get _activitiesRef {
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('activities');
  }

  ActivityProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _init();
      } else {
        _activities = [];
        notifyListeners();
      }
    });
  }

  Future<void> _init() async {
    if (_activitiesRef == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      // Get the last 50 activities sorted by timestamp descending
      final snapshot = await _activitiesRef!
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();
          
      _activities = snapshot.docs.map((doc) {
        return AppActivity.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      debugPrint("Error loading activities: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logActivity({
    required String title,
    required String description,
    required String type,
    String? referenceId,
  }) async {
    if (_activitiesRef == null) return;
    
    final newId = const Uuid().v4();
    final activity = AppActivity(
      id: newId,
      title: title,
      description: description,
      timestamp: DateTime.now(),
      type: type,
      referenceId: referenceId,
    );
    
    try {
      await _activitiesRef!.doc(newId).set(activity.toJson());
      _activities.insert(0, activity); // Add to the top of the list locally
      // Keep only the latest 50 locally to prevent unbounded growth
      if (_activities.length > 50) {
        _activities.removeLast();
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding activity: $e");
    }
  }
}
