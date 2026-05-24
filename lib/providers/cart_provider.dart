import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';

class CartProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<CartItemModel> _items = [];
  String? _userId;

  List<CartItemModel> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalAmount => _items.fold(0.0, (sum, item) => sum + item.total);
  bool isInCart(String productId) => _items.any((i) => i.product.id == productId);
  int getQuantity(String productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    return index == -1 ? 0 : _items[index].quantity;
  }

  // Load cart from Supabase for this user
  Future<void> loadCart(String userId) async {
    _userId = userId;
    try {
      final data = await _supabase
          .from('carts')
          .select('quantity, product_id, products(*)')
          .eq('customer_id', userId);

      _items = [];
      for (final row in data) {
        final productData = row['products'];
        if (productData != null) {
          final product = ProductModel(
            id: productData['id'],
            vendorId: productData['vendor_id'],
            name: productData['name'],
            description: productData['description'] ?? '',
            price: (productData['price'] as num).toDouble(),
            unit: productData['unit'] ?? '',
            imageUrl: productData['image_url'] ?? '',
            category: productData['category'] ?? '',
          );
          _items.add(CartItemModel(product: product, quantity: row['quantity']));
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  // Add item to Supabase cart
  Future<void> addItem(ProductModel product) async {
    if (_userId == null) return;

    final index = _items.indexWhere((i) => i.product.id == product.id);

    if (index != -1) {
      // Already in cart — increase quantity
      final newQty = _items[index].quantity + 1;
      _items[index] = _items[index].copyWith(quantity: newQty);

      await _supabase
          .from('carts')
          .update({'quantity': newQty})
          .eq('customer_id', _userId!)
          .eq('product_id', product.id);
    } else {
      // New item
      _items.add(CartItemModel(product: product));

      await _supabase.from('carts').insert({
        'customer_id': _userId,
        'product_id': product.id,
        'quantity': 1,
      });
    }
    notifyListeners();
  }

  // Decrease quantity or remove
  Future<void> decreaseQuantity(String productId) async {
    if (_userId == null) return;

    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;

    if (_items[index].quantity > 1) {
      final newQty = _items[index].quantity - 1;
      _items[index] = _items[index].copyWith(quantity: newQty);

      await _supabase
          .from('carts')
          .update({'quantity': newQty})
          .eq('customer_id', _userId!)
          .eq('product_id', productId);
    } else {
      _items.removeAt(index);

      await _supabase
          .from('carts')
          .delete()
          .eq('customer_id', _userId!)
          .eq('product_id', productId);
    }
    notifyListeners();
  }

  // Remove item completely
  Future<void> removeItem(String productId) async {
    if (_userId == null) return;

    _items.removeWhere((i) => i.product.id == productId);

    await _supabase
        .from('carts')
        .delete()
        .eq('customer_id', _userId!)
        .eq('product_id', productId);

    notifyListeners();
  }

  // Clear entire cart
  Future<void> clearCart() async {
  final userId = _userId;
  _items = [];
  _userId = null;

  if (userId != null) {
    await _supabase
        .from('carts')
        .delete()
        .eq('customer_id', userId);
  }
  notifyListeners();
}
 }