import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order.dart';
import '../models/ingredient.dart';
import 'inventory_provider.dart';
import 'recipe_provider.dart';
import 'package:uuid/uuid.dart';

class SalesProvider with ChangeNotifier {
  List<AppOrder> _orders = [];
  bool _isLoading = false;

  List<AppOrder> get orders => _orders;
  bool get isLoading => _isLoading;

  String? get uid => FirebaseAuth.instance.currentUser?.uid;
  CollectionReference? get _ordersRef {
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('orders');
  }

  SalesProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _init();
      } else {
        _orders = [];
        notifyListeners();
      }
    });
  }

  Future<void> _init() async {
    if (_ordersRef == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _ordersRef!.get();
      _orders = snapshot.docs.map((doc) {
        return AppOrder.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      debugPrint("Error loading orders: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addOrder(AppOrder order) async {
    if (_ordersRef == null) return;
    
    final newId = const Uuid().v4();
    order.id = newId;
    
    try {
      await _ordersRef!.doc(newId).set(order.toJson());
      _orders.add(order);
      
      // Log activity
      final activityRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('activities').doc();
      await activityRef.set({
        'id': activityRef.id,
        'title': 'New Order Received',
        'description': '${order.quantity}x ${order.productName}',
        'timestamp': DateTime.now().toIso8601String(),
        'type': 'order_placed',
        'referenceId': newId,
      });

      notifyListeners();
    } catch (e) {
      debugPrint("Error adding order: $e");
    }
  }

  Future<void> updateOrder(AppOrder order, {InventoryProvider? inventory, RecipeProvider? recipe}) async {
    if (_ordersRef == null) return;
    try {
      final index = _orders.indexWhere((o) => o.id == order.id);
      AppOrder? oldOrder;
      if (index != -1) {
        oldOrder = _orders[index];
      }

      await _ordersRef!.doc(order.id).update(order.toJson());
      
      if (index != -1) {
        _orders[index] = order;
        
        // Log status change activity if changed
        if (oldOrder != null && oldOrder.orderStatus != order.orderStatus) {
          final activityRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('activities').doc();
          await activityRef.set({
            'id': activityRef.id,
            'title': 'Order ${order.orderStatus}',
            'description': 'Status updated for ${order.customerName}',
            'timestamp': DateTime.now().toIso8601String(),
            'type': 'status_changed',
            'referenceId': order.id,
          });

          // Deduct inventory when delivered
          if (order.orderStatus == 'Delivered' && inventory != null && recipe != null) {
            final matchingRecipe = recipe.recipes.where((r) => r.name == order.productName).firstOrNull;
            if (matchingRecipe != null && matchingRecipe.yieldAmount > 0) {
              double multiplier = order.quantity / matchingRecipe.yieldAmount;
              for (var recipeIng in matchingRecipe.ingredients) {
                final invItem = inventory.ingredients.where((i) => i.id == recipeIng.ingredientId || i.name == recipeIng.name).firstOrNull;
                if (invItem != null) {
                  double usedQty = recipeIng.quantity * multiplier;
                  invItem.quantityAvailable -= usedQty;
                  invItem.totalStockUsed += usedQty;
                  
                  invItem.history.add(IngredientTransaction(
                    date: DateTime.now(),
                    amount: usedQty,
                    type: 'Used',
                  ));
                  
                  await inventory.updateIngredient(invItem);
                }
              }
            }
          }
        }
        
        // Log payment activity if changed to Paid
        if (oldOrder != null && oldOrder.paymentStatus != order.paymentStatus && order.paymentStatus == 'Paid') {
          final activityRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('activities').doc();
          await activityRef.set({
            'id': activityRef.id,
            'title': 'Payment Confirmed',
            'description': '₹${order.amount.toStringAsFixed(2)} from ${order.customerName}',
            'timestamp': DateTime.now().toIso8601String(),
            'type': 'payment_confirmed',
            'referenceId': order.id,
          });
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error updating order: $e");
    }
  }

  Future<void> deleteOrder(String id) async {
    if (_ordersRef == null) return;
    try {
      await _ordersRef!.doc(id).delete();
      _orders.removeWhere((o) => o.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting order: $e");
    }
  }
}
