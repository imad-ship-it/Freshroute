import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';
import '../models/vendor_model.dart';

class ProductProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<VendorModel> _vendors = [];
  List<ProductModel> _products = [];
  bool _isLoading = false;

  List<VendorModel> get vendors => _vendors;
  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;

  // Load all vendors from vendor_profiles table
  Future<void> loadVendors() async {
  _isLoading = true;
  WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());

  try {
    final data = await _supabase
        .from('vendor_profiles')
        .select()
        .order('created_at', ascending: false);

    _vendors = (data as List).map((v) => VendorModel(
      id: v['id'],
      name: v['farm_name'] ?? 'Unknown Farm',
      category: v['category'] ?? '',
      bio: v['bio'] ?? '',
      imageUrl: v['image_url'] ?? '',
      rating: (v['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: 0,
      isLive: v['is_live'] ?? false,
    )).toList();

  } catch (e) {
    debugPrint('Error loading vendors: $e');
  }

  _isLoading = false;
  WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
}

Future<void> loadProducts() async {
  try {
    final data = await _supabase
        .from('products')
        .select()
        .order('created_at', ascending: false);

    _products = (data as List).map((p) => ProductModel(
      id: p['id'],
      vendorId: p['vendor_id'],
      name: p['name'] ?? '',
      description: p['description'] ?? '',
      price: (p['price'] as num).toDouble(),
      unit: p['unit'] ?? '',
      imageUrl: p['image_url'] ?? '',
      category: p['category'] ?? '',
    )).toList();

  } catch (e) {
    debugPrint('Error loading products: $e');
  }

  WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
}

  // Search products
  List<ProductModel> searchProducts(String query) {
    final q = query.toLowerCase();
    return _products.where((p) =>
        p.name.toLowerCase().contains(q) ||
        p.category.toLowerCase().contains(q)).toList();
  }

  // Get products by vendor
  List<ProductModel> getProductsByVendor(String vendorId) {
    return _products.where((p) => p.vendorId == vendorId).toList();
  }

  // Get vendor by id
  VendorModel? getVendorById(String vendorId) {
    try {
      return _vendors.firstWhere((v) => v.id == vendorId);
    } catch (e) {
      return null;
    }
  }

  // Filter by category
  List<ProductModel> getProductsByCategory(String category) {
    if (category == 'All') return _products;
    return _products.where((p) => p.category == category).toList();
  }
}