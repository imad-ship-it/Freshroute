import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/farmer_product_provider.dart';
import '../../models/product_model.dart';
import '../../helpers/image_upload_helper.dart';
import '../../theme/app_colors.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  String _selectedCategory = 'Vegetables';
  String _selectedUnit = 'per kg';
  String? _imageUrl;
  bool _isUploading = false;
  bool _isLoading = false;

  final List<String> _categories = ['Vegetables', 'Fruits', 'Dairy & Eggs', 'Herbs', 'Breads'];
  final List<String> _units = ['per kg', 'per bunch', 'per dozen', 'per litre', 'per loaf', 'per punnet', 'pack of 6'];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    setState(() => _isUploading = true);
    final url = await ImageUploadHelper.pickAndUpload(context, 'products');
    setState(() {
      _imageUrl = url;
      _isUploading = false;
    });
  }

  Future<void> _handleAdd() async {
    final farmerProvider = Provider.of<FarmerProductProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    setState(() => _isLoading = true);

    final newProduct = ProductModel(
      id: '',
      vendorId: auth.userId ?? '',
      name: _nameController.text.trim().isEmpty ? 'New Product' : _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? 'No description.' : _descriptionController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0.0,
      unit: _selectedUnit,
      imageUrl: _imageUrl ?? 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400',
      category: _selectedCategory,
    );

    await farmerProvider.addProduct(newProduct, auth.userId ?? '');

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added successfully!'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Product'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image picker
            const Text('Product Image', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _isUploading ? null : _pickImage,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: _isUploading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : _imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(_imageUrl!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 40, color: AppColors.outline),
                              SizedBox(height: 8),
                              Text('Tap to upload image', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.outline)),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 20),

            // Product Name
            const Text('Product Name', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
            const SizedBox(height: 8),
            TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'e.g. Organic Tomatoes', prefixIcon: Icon(Icons.label_outline, color: AppColors.outline))),
            const SizedBox(height: 20),

            // Description
            const Text('Description', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
            const SizedBox(height: 8),
            TextField(controller: _descriptionController, maxLines: 3, decoration: const InputDecoration(hintText: 'Describe your product...', prefixIcon: Icon(Icons.description_outlined, color: AppColors.outline))),
            const SizedBox(height: 20),

            // Price
            const Text('Price (\$)', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
            const SizedBox(height: 8),
            TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'e.g. 3.50', prefixIcon: Icon(Icons.attach_money, color: AppColors.outline))),
            const SizedBox(height: 20),

            // Category
            const Text('Category', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
              child: DropdownButton<String>(
                value: _selectedCategory,
                isExpanded: true,
                underline: const SizedBox(),
                style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.onSurface),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
            ),
            const SizedBox(height: 20),

            // Unit
            const Text('Unit', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
              child: DropdownButton<String>(
                value: _selectedUnit,
                isExpanded: true,
                underline: const SizedBox(),
                style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.onSurface),
                items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                onChanged: (val) => setState(() => _selectedUnit = val!),
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _handleAdd,
              child: _isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
                  : const Text('Add Product'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}