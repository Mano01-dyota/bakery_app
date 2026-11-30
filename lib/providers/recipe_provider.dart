import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recipe.dart';
import 'package:uuid/uuid.dart';

class RecipeProvider with ChangeNotifier {
  List<Recipe> _recipes = [];
  bool _isLoading = false;

  List<Recipe> get recipes => _recipes;
  bool get isLoading => _isLoading;

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  CollectionReference? get _recipesRef {
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('recipes');
  }

  RecipeProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _init();
      } else {
        _recipes = [];
        notifyListeners();
      }
    });
  }

  Future<void> _init() async {
    if (_recipesRef == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _recipesRef!.get();
      _recipes = snapshot.docs.map((doc) {
        return Recipe.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      debugPrint("Error loading recipes: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRecipe(Recipe recipe) async {
    if (_recipesRef == null) return;
    
    final newId = const Uuid().v4();
    recipe.id = newId;
    
    try {
      await _recipesRef!.doc(newId).set(recipe.toJson());
      _recipes.add(recipe);
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding recipe: $e");
    }
  }

  Future<void> updateRecipe(Recipe recipe) async {
    if (_recipesRef == null) return;
    try {
      await _recipesRef!.doc(recipe.id).update(recipe.toJson());
      final index = _recipes.indexWhere((r) => r.id == recipe.id);
      if (index != -1) {
        _recipes[index] = recipe;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating recipe: $e");
    }
  }

  Future<void> deleteRecipe(String id) async {
    if (_recipesRef == null) return;
    try {
      await _recipesRef!.doc(id).delete();
      _recipes.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting recipe: $e");
    }
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    recipe.isFavorite = !recipe.isFavorite;
    await updateRecipe(recipe);
  }
}
