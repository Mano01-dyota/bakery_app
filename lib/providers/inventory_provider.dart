import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/ingredient.dart';
import 'package:uuid/uuid.dart';

class InventoryProvider with ChangeNotifier {
  List<Ingredient> _ingredients = [];
  bool _isLoading = false;

  List<Ingredient> get ingredients => _ingredients;
  bool get isLoading => _isLoading;

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  CollectionReference? get _ingredientsRef {
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('ingredients');
  }

  InventoryProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _init();
      } else {
        _ingredients = [];
        notifyListeners();
      }
    });
  }

  Future<void> _init() async {
    if (_ingredientsRef == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _ingredientsRef!.get();
      _ingredients = snapshot.docs.map((doc) {
        return Ingredient.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      debugPrint("Error loading ingredients: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addIngredient(Ingredient ingredient) async {
    if (_ingredientsRef == null) return;
    
    final newId = const Uuid().v4();
    ingredient.id = newId;
    
    try {
      await _ingredientsRef!.doc(newId).set(ingredient.toJson());
      _ingredients.add(ingredient);
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding ingredient: $e");
    }
  }

  Future<void> updateIngredient(Ingredient ingredient) async {
    if (_ingredientsRef == null) return;
    try {
      await _ingredientsRef!.doc(ingredient.id).update(ingredient.toJson());
      final index = _ingredients.indexWhere((i) => i.id == ingredient.id);
      if (index != -1) {
        _ingredients[index] = ingredient;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating ingredient: $e");
    }
  }

  Future<void> deleteIngredient(String id) async {
    if (_ingredientsRef == null) return;
    try {
      await _ingredientsRef!.doc(id).delete();
      _ingredients.removeWhere((i) => i.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting ingredient: $e");
    }
  }

  Ingredient? getIngredientById(String id) {
    try {
      return _ingredients.firstWhere((i) => i.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Ingredient> searchIngredients(String query) {
    if (query.isEmpty) return _ingredients;
    return _ingredients
        .where((i) => i.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
