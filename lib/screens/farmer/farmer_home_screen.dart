import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/farmer_product_provider.dart';
import '../../theme/app_colors.dart';

class FarmerHomeScreen extends StatefulWidget {
  const FarmerHomeScreen({super.key});

  @override
  State<FarmerHomeScreen> createState() => _FarmerHomeScreenState();
}

class _FarmerHomeScreenState extends State<FarmerHomeScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final farmerProvider = Provider.of<FarmerProductProvider>(context, listen: false);
    await farmerProvider.loadProducts(auth.userId ?? '');
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final farmerProvider = context.watch<FarmerProductProvider>();
    final products = farmerProvider.products;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Products'),
        actions: [
          IconButton(
  icon: const Icon(Icons.receipt_long_outlined),
  onPressed: () => Navigator.pushNamed(context, '/farmer-orders'),
),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/farmer-profile'),
          ),
          IconButton(
  icon: const Icon(Icons.logout),
  onPressed: () async {
    
    context.read<FarmerProductProvider>().clearVendorId();
    await auth.logout();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  },
),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${auth.userName ?? 'Farmer'} 👨‍🌾',
                        style: const TextStyle(fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${products.length} product${products.length == 1 ? '' : 's'} listed',
                        style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.white),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.inventory_2_outlined, size: 80, color: AppColors.outlineVariant),
                              const SizedBox(height: 16),
                              const Text('No products yet', style: TextStyle(fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant)),
                              const SizedBox(height: 8),
                              const Text('Tap + to add your first product', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.outline)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      product.imageUrl,
                                      width: 70, height: 70, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 70, height: 70,
                                        color: AppColors.secondaryContainer,
                                        child: const Icon(Icons.image, color: AppColors.primary),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(product.name, style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                                        const SizedBox(height: 2),
                                        Text(product.category, style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppColors.onSurfaceVariant)),
                                        const SizedBox(height: 4),
                                        Text('\$${product.price.toStringAsFixed(2)} ${product.unit}', style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                    onPressed: () {
                                      farmerProvider.removeProduct(product.id, auth.userId ?? '');
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Product removed'),
                                          backgroundColor: AppColors.error,
                                          duration: Duration(seconds: 2),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add-product'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: AppColors.white),
        label: const Text('Add Product', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: AppColors.white)),
      ),
    );
  }
}