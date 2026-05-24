import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../providers/farmer_product_provider.dart';


class FarmerProfileScreen extends StatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _imageUrlController = TextEditingController();
  String _selectedCategory = 'Organic Vegetables';
  bool _isEditing = false;

  final List<String> _categories = [
    'Organic Vegetables', 'Fresh Fruits', 'Dairy & Eggs', 'Herbs & Spices', 'Breads & Grains'
  ];

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _nameController.text = auth.userName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isEditing = !_isEditing),
            child: Text(_isEditing ? 'Done' : 'Edit', style: const TextStyle(fontFamily: 'Inter', color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: () async {
                  context.read<FarmerProductProvider>().clearVendorId();
              await auth.logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  // Profile image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: _imageUrlController.text.isNotEmpty
                        ? Image.network(_imageUrlController.text, width: 80, height: 80, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildAvatarFallback(auth))
                        : _buildAvatarFallback(auth),
                  ),
                  const SizedBox(height: 12),
                  Text(auth.userName ?? 'Farmer', style: const TextStyle(fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
                  const SizedBox(height: 4),
                  Text(auth.userEmail ?? '', style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.secondaryContainer, borderRadius: BorderRadius.circular(999)),
                    child: const Text('Farmer', style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Editable fields
            const Text('Farm Details', style: TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Farm Name', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    enabled: _isEditing,
                    decoration: const InputDecoration(hintText: 'Enter your farm name', prefixIcon: Icon(Icons.store, color: AppColors.outline)),
                  ),
                  const SizedBox(height: 16),

                  const Text('Bio', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _bioController,
                    enabled: _isEditing,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Tell customers about your farm...', prefixIcon: Icon(Icons.info_outline, color: AppColors.outline)),
                  ),
                  const SizedBox(height: 16),

                  const Text('Profile Image URL', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _imageUrlController,
                    enabled: _isEditing,
                    decoration: const InputDecoration(hintText: 'https://...', prefixIcon: Icon(Icons.image_outlined, color: AppColors.outline)),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),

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
                      onChanged: _isEditing ? (val) => setState(() => _selectedCategory = val!) : null,
                    ),
                  ),

                  if (_isEditing) ...[
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _isEditing = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile saved!'), backgroundColor: AppColors.primary, behavior: SnackBarBehavior.floating),
                        );
                      },
                      child: const Text('Save Profile'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarFallback(AuthProvider auth) {
    return CircleAvatar(
      radius: 40,
      backgroundColor: AppColors.secondaryContainer,
      child: Text(
        (auth.userName ?? 'F')[0].toUpperCase(),
        style: const TextStyle(fontFamily: 'Inter', fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary),
      ),
    );
  }
}