import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../helpers/image_upload_helper.dart';

class FarmerSetupScreen extends StatefulWidget {
  const FarmerSetupScreen({super.key});

  @override
  State<FarmerSetupScreen> createState() => _FarmerSetupScreenState();
}

class _FarmerSetupScreenState extends State<FarmerSetupScreen> {
  final _supabase = Supabase.instance.client;
  final _farmNameController = TextEditingController();
  final _bioController = TextEditingController();
  String _selectedCategory = 'Organic Vegetables';
  bool _isLoading = false;
  String? _imageUrl;
  bool _isUploading = false;

  final List<String> _categories = [
    'Organic Vegetables', 'Fresh Fruits', 'Dairy & Eggs', 'Herbs & Spices', 'Breads & Grains'
  ];

  @override
  void dispose() {
    _farmNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }
  Future<void> _pickImage() async {
  setState(() => _isUploading = true);
  final url = await ImageUploadHelper.pickAndUpload(context, 'vendors');
  setState(() {
    _imageUrl = url;
    _isUploading = false;
  });
}

  Future<void> _handleContinue() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    setState(() => _isLoading = true);

    try {
      await _supabase.from('vendor_profiles').insert({
        'user_id': auth.userId,
        'farm_name': _farmNameController.text.trim().isEmpty
            ? '${auth.userName}\'s Farm'
            : _farmNameController.text.trim(),
        'bio': _bioController.text.trim().isEmpty
            ? 'Fresh produce from our farm.'
            : _bioController.text.trim(),
        'category': _selectedCategory,
        'image_url': _imageUrl ?? 'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=400',
        'rating': 0.0,
        'is_live': false,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile set up! Welcome to FreshRoute 🌿'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pushReplacementNamed(context, '/farmer-home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text('Set Up Your Farm 🌿', style: TextStyle(fontFamily: 'Inter', fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
              const SizedBox(height: 8),
              const Text('This info will show to customers browsing your products.', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.onSurfaceVariant, height: 1.5)),
              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Farm Name', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _farmNameController,
                      decoration: InputDecoration(
                        hintText: '${auth.userName ?? 'My'}\'s Farm',
                        prefixIcon: const Icon(Icons.store, color: AppColors.outline),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text('Bio', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _bioController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Tell customers about your farm...',
                        prefixIcon: Icon(Icons.info_outline, color: AppColors.outline),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text('Farm Image', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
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
                  Text('Tap to upload farm image', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.outline)),
                ],
              ),
  ),
),
                    const SizedBox(height: 20),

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
                    const SizedBox(height: 32),

                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleContinue,
                      child: _isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
                          : const Text('Continue to Dashboard'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}