import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class FarmerProductProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<ProductModel> _products = [];
  String? _vendorId;

  List<ProductModel> get products => _products;

  // Get vendor profile id for this farmer
  Future<String?> _getVendorId(String userId) async {
    try {
      final data = await _supabase
          .from('vendor_profiles')
          .select('id')
          .eq('user_id', userId)
          .single();
      _vendorId = data['id'];
      return _vendorId;
    } catch (e) {
      return null;
    }
  }

  void clearVendorId() {
    _vendorId = null;
    _products = [];
    notifyListeners();
  }

  // Load products for this farmer
  Future<void> loadProducts(String userId) async {
    try {
      final vendorId = await _getVendorId(userId);
      if (vendorId == null) return;

      final data = await _supabase
          .from('products')
          .select()
          .eq('vendor_id', vendorId)
          .order('created_at', ascending: false);

      _products = (data as List)
          .map((p) => ProductModel(
                id: p['id'],
                vendorId: p['vendor_id'],
                name: p['name'] ?? '',
                description: p['description'] ?? '',
                price: (p['price'] as num).toDouble(),
                unit: p['unit'] ?? '',
                imageUrl: p['image_url'] ?? '',
                category: p['category'] ?? '',
              ))
          .toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading products: $e');
    }
  }

  // Add product
  Future<void> addProduct(ProductModel product, String userId) async {
    try {
      final vendorId = await _getVendorId(userId);
      if (vendorId == null) return;

      await _supabase.from('products').insert({
        'vendor_id': vendorId,
        'name': product.name,
        'description': product.description,
        'price': product.price,
        'unit': product.unit,
        'image_url': product.imageUrl,
        'category': product.category,
      });

      await loadProducts(userId);
    } catch (e) {
      debugPrint('Error adding product: $e');
    }
  }

  // Remove product
  Future<void> removeProduct(String productId, String userId) async {
    try {
      await _supabase.from('products').delete().eq('id', productId);
      await loadProducts(userId);
    } catch (e) {
      debugPrint('Error removing product: $e');
    }
  }
}
