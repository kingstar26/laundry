import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/service_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/order_model.dart';
import '../../services/location_service.dart';
import '../../services/payment_service.dart';
import '../../utils/validators.dart';

class PlaceOrderScreen extends StatefulWidget {
  const PlaceOrderScreen({super.key});

  @override
  State<PlaceOrderScreen> createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> {
  final Map<String, int> _selectedItems = {};
  bool _requiresDelivery = false;
  final _deliveryAddressController = TextEditingController();
  final _notesController = TextEditingController();
  double _deliveryFee = 0.0;
  final LocationService _locationService = LocationService();
  Map<String, double>? _deliveryLocation;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ServiceProvider>(context, listen: false).loadServices();
    });
  }

  @override
  void dispose() {
    _deliveryAddressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateQuantity(String serviceId, int delta) {
    setState(() {
      final currentQuantity = _selectedItems[serviceId] ?? 0;
      final newQuantity = (currentQuantity + delta).clamp(0, 100);
      if (newQuantity == 0) {
        _selectedItems.remove(serviceId);
      } else {
        _selectedItems[serviceId] = newQuantity;
      }
    });
  }

  double _calculateTotal() {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    double total = 0.0;
    for (var entry in _selectedItems.entries) {
      final service = serviceProvider.getServiceById(entry.key);
      if (service != null) {
        total += service.price * entry.value;
      }
    }
    return total + (_requiresDelivery ? _deliveryFee : 0);
  }

  List<OrderItem> _getOrderItems() {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    final items = <OrderItem>[];
    for (var entry in _selectedItems.entries) {
      final service = serviceProvider.getServiceById(entry.key);
      if (service != null) {
        items.add(OrderItem(
          serviceId: service.id,
          serviceName: service.name,
          quantity: entry.value,
          price: service.price,
        ));
      }
    }
    return items;
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        setState(() {
          _deliveryLocation = {
            'latitude': position.latitude,
            'longitude': position.longitude,
          };
        });

        // Calculate delivery fee based on distance
        final fee = await _locationService.calculateDeliveryFee(
          position.latitude,
          position.longitude,
        );
        setState(() {
          _deliveryFee = fee;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not get location. Please enter address manually.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one item')),
      );
      return;
    }

    if (_requiresDelivery && _deliveryAddressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter delivery address')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      context.push('/login');
      return;
    }

    final user = authProvider.user!;
    final orderItems = _getOrderItems();

    final orderId = await orderProvider.createOrder(
      userId: user.id,
      userName: user.name,
      userPhone: user.phoneNumber,
      userEmail: user.email,
      items: orderItems,
      deliveryFee: _requiresDelivery ? _deliveryFee : 0,
      requiresDelivery: _requiresDelivery,
      deliveryAddress: _requiresDelivery ? _deliveryAddressController.text : null,
      deliveryLocation: _deliveryLocation,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    if (mounted) {
      // Order created - prompt for M-Pesa payment
      await _showMpesaPaymentDialog(orderId, _calculateTotal());
    }
  }

  Future<void> _showMpesaPaymentDialog(String orderId, double amount) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    final phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    final formKey = GlobalKey<FormState>();
    bool isProcessing = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Pay with M-Pesa',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text('Amount: KES ${amount.toStringAsFixed(0)}'),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        hintText: '07XXXXXXXX or +2547XXXXXXXX',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (!isValidKenyanPhone(value)) return 'Enter a valid Kenyan phone (07XXXXXXXX or +2547XXXXXXXX)';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isProcessing ? null : () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isProcessing
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) return;
                                    setState(() {
                                      isProcessing = true;
                                    });

                                    // Normalize phone to +2547XXXXXXXX
                                    String phone = phoneController.text.trim();
                                    if (phone.startsWith('0')) {
                                      phone = '+254${phone.substring(1)}';
                                    }

                                    try {
                                      // NOTE: In production this should call a backend which then makes
                                      // the M-Pesa STK Push request to Safaricom's API with secure credentials.
                                      // Here we simulate the flow and show instructive UI.
                                      final paymentService = Provider.of<PaymentService>(context, listen: false);
                                      final success = await paymentService.initiateMpesaPayment(
                                        phoneNumber: phone,
                                        amount: amount,
                                        orderId: orderId,
                                      );
                                      if (!success) throw Exception('M-Pesa initiation failed');

                                      // Simulate immediate success for local demo
                                      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
                                      await orderProvider.updatePaymentStatus(orderId, PaymentStatus.paid);

                                      if (mounted) {
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Payment initiated — check your phone for M-Pesa prompt')),
                                        );
                                        // Return to dashboard
                                        context.go('/dashboard');
                                      }
                                    } catch (e) {
                                      setState(() {
                                        isProcessing = false;
                                      });
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Payment failed: $e')),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                            ),
                            child: isProcessing
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Text('Pay with M-Pesa'),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceProvider = Provider.of<ServiceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Order'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: serviceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Services List
                  const Text(
                    'Select Services',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...serviceProvider.services.map((service) {
                    final quantity = _selectedItems[service.id] ?? 0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            service.name[0].toUpperCase(),
                            style: TextStyle(color: Colors.blue.shade900),
                          ),
                        ),
                        title: Text(service.name),
                        subtitle: Text('KES ${service.price.toStringAsFixed(0)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: quantity > 0
                                  ? () => _updateQuantity(service.id, -1)
                                  : null,
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(fontSize: 18),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => _updateQuantity(service.id, 1),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // Delivery Options
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Delivery Options',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            title: const Text('Home Delivery'),
                            subtitle: Text(_deliveryFee > 0
                                ? 'KES ${_deliveryFee.toStringAsFixed(0)} delivery fee'
                                : 'Calculate delivery fee'),
                            value: _requiresDelivery,
                            onChanged: (value) {
                              setState(() {
                                _requiresDelivery = value;
                                if (value) {
                                  _deliveryFee = 200.0; // Default fee
                                } else {
                                  _deliveryFee = 0.0;
                                  _deliveryLocation = null;
                                }
                              });
                            },
                          ),
                          if (_requiresDelivery) ...[
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _isLoadingLocation
                                  ? null
                                  : _getCurrentLocation,
                              icon: _isLoadingLocation
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.location_on),
                              label: Text(_deliveryLocation != null
                                  ? 'Location Set'
                                  : 'Get My Location'),
                            ),
                            if (_deliveryLocation != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Lat: ${_deliveryLocation!['latitude']!.toStringAsFixed(4)}, '
                                  'Lng: ${_deliveryLocation!['longitude']!.toStringAsFixed(4)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _deliveryAddressController,
                              decoration: const InputDecoration(
                                labelText: 'Delivery Address',
                                hintText: 'Enter your full address',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Notes
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Special Instructions (Optional)',
                      hintText: 'Any special requests or instructions',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),

                  const SizedBox(height: 24),

                  // Order Summary
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._selectedItems.entries.map((entry) {
                            final service =
                                serviceProvider.getServiceById(entry.key);
                            if (service == null) return const SizedBox();
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${service.name} x${entry.value}'),
                                  Text(
                                    'KES ${(service.price * entry.value).toStringAsFixed(0)}',
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (_requiresDelivery) ...[
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Delivery Fee'),
                                Text('KES ${_deliveryFee.toStringAsFixed(0)}'),
                              ],
                            ),
                          ],
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'KES ${_calculateTotal().toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Place Order Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Place Order',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

