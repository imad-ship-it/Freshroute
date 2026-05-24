import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';

class FarmerOrdersScreen extends StatefulWidget {
  const FarmerOrdersScreen({super.key});

  @override
  State<FarmerOrdersScreen> createState() => _FarmerOrdersScreenState();
}

class _FarmerOrdersScreenState extends State<FarmerOrdersScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    try {
      // Get vendor profile id for this farmer
      final vendorData = await _supabase
          .from('vendor_profiles')
          .select('id')
          .eq('user_id', auth.userId ?? '')
          .single();

      final vendorId = vendorData['id'];

      // Get all products for this vendor
      final products = await _supabase
          .from('products')
          .select('id, name')
          .eq('vendor_id', vendorId);

      final productIds = (products as List).map((p) => p['id']).toList();

      if (productIds.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      // Get order items that contain this vendor's products
      final orderItems = await _supabase
          .from('order_items')
          .select('order_id, product_id, quantity, price')
          .inFilter('product_id', productIds);

      // Group by order id
      final Map<String, List<Map<String, dynamic>>> grouped = {};
      for (final item in orderItems) {
        final orderId = item['order_id'];
        if (!grouped.containsKey(orderId)) {
          grouped[orderId] = [];
        }
        // Find product name
        final product = (products as List).firstWhere(
          (p) => p['id'] == item['product_id'],
          orElse: () => {'name': 'Unknown'},
        );
        grouped[orderId]!.add({
          ...item,
          'product_name': product['name'],
        });
      }

      // Get order details for each order
      final List<Map<String, dynamic>> fullOrders = [];
      for (final orderId in grouped.keys) {
        final order = await _supabase
            .from('orders')
            .select('id, status, created_at, delivery_address, total_amount')
            .eq('id', orderId)
            .single();

        fullOrders.add({
          'order': order,
          'items': grouped[orderId],
        });
      }

      // Sort by date newest first
      fullOrders.sort((a, b) {
        final aDate = DateTime.parse(a['order']['created_at']);
        final bDate = DateTime.parse(b['order']['created_at']);
        return bDate.compareTo(aDate);
      });

      setState(() {
        _orders = fullOrders;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading orders: $e');
      setState(() => _isLoading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'out_for_delivery':
        return Colors.purple;
      case 'delivered':
        return AppColors.primary;
      case 'cancelled':
        return AppColors.error;
      default:
        return Colors.orange;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'preparing':
        return 'Preparing';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  Future<void> _updateStatus(String orderId, String newStatus) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': newStatus})
          .eq('id', orderId);
      await _loadOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order status updated!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error updating status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Orders'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.receipt_long_outlined, size: 80, color: AppColors.outlineVariant),
                      SizedBox(height: 16),
                      Text('No orders yet', style: TextStyle(fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant)),
                      SizedBox(height: 8),
                      Text('Orders will appear here when customers buy your products.', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.outline)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index]['order'];
                    final items = _orders[index]['items'] as List;
                    final status = order['status'] ?? 'pending';
                    final date = DateTime.parse(order['created_at']);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order ID + status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order #${order['id'].toString().substring(0, 8)}',
                                style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.onSurface),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _statusColor(status).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _statusLabel(status),
                                  style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor(status)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Items
                          ...items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${item['product_name']} x${item['quantity']}',
                                  style: const TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppColors.onSurfaceVariant),
                                ),
                                Text(
                                  '\$${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                                  style: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.onSurface),
                                ),
                              ],
                            ),
                          )),

                          const Divider(height: 20),

                          // Date + total
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${date.day}/${date.month}/${date.year}',
                                style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppColors.outline),
                              ),
                              Text(
                                'Total: \$${order['total_amount'].toStringAsFixed(2)}',
                                style: const TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Update status dropdown
                          Row(
                            children: [
                              const Text('Update Status:', style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppColors.onSurfaceVariant)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: DropdownButton<String>(
                                    value: status,
                                    isExpanded: true,
                                    underline: const SizedBox(),
                                    style: const TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppColors.onSurface),
                                    items: const [
                                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                                      DropdownMenuItem(value: 'preparing', child: Text('Preparing')),
                                      DropdownMenuItem(value: 'out_for_delivery', child: Text('Out for Delivery')),
                                      DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                                      DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                                    ],
                                    onChanged: (val) {
                                      if (val != null && val != status) {
                                        _updateStatus(order['id'], val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}