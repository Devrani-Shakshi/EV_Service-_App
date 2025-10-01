import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vehicalapp/Shopping.dart';
import 'package:vehicalapp/payment_sucess.dart';

enum CheckoutStep { address, payment }

class CheckoutScreen extends StatefulWidget {
  final String productId;
  final String productName;
  final Product? product;
  final String shopkeeperUID;

  const CheckoutScreen({
    super.key,
    required this.productId,
    required this.productName,
    this.product,
    required this.shopkeeperUID,
    required String shopkeeperUId,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  CheckoutStep _currentStep = CheckoutStep.address;
  Product? _product;

  final _addressFormKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  String? _selectedState;
  final List<String> _indianStates = const [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Delhi',
    'Puducherry',
  ];
  String _userId = '';

  final _paymentFormKey = GlobalKey<FormState>();
  String? _selectedPaymentMethod;
  final List<String> _paymentMethods = [
    'Credit Card',
    'Debit Card',
    'UPI',
    'Cash on Delivery',
  ];
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _upiIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _initializeUserAndProduct();
  }

  Future<void> _initializeUserAndProduct() async {
    final user = FirebaseAuth.instance.currentUser;
    _nameController = TextEditingController(text: user?.displayName ?? '');

    if (user != null) {
      setState(() => _userId = user.uid);
      _fetchExistingAddress(user.uid);
      await _fetchProductDetails(widget.productId);
    } else {
      _showError('User not logged in.');
    }
    _animationController.forward();
  }

  Future<void> _fetchProductDetails(String productId) async {
    if (widget.product != null) {
      _product = widget.product;
      setState(() {});
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .get();
      if (doc.exists) {
        setState(() => _product = Product.fromFirestore(doc));
      } else {
        _showError('Product not found.');
      }
    } catch (e) {
      _showError('Failed to fetch product: $e');
    }
  }

  Future<void> _fetchExistingAddress(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('userAddresses')
          .doc(uid)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _phoneController.text = data['phoneNumber'] ?? '';
          _addressController.text = data['fullAddress'] ?? '';
          _pincodeController.text = data['pincode'] ?? '';
          _selectedState = data['state'] as String?;
        });
      }
    } catch (e) {
      debugPrint('Error fetching address: $e');
    }
  }

  Future<void> _handleAddressSubmit() async {
    if (!_addressFormKey.currentState!.validate()) return;
    if (_userId.isEmpty) {
      _showError('Authentication error.');
      return;
    }

    final addressData = {
      'userId': _userId,
      'userName': _nameController.text.trim(),
      'phoneNumber': _phoneController.text.trim(),
      'fullAddress': _addressController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'state': _selectedState,
      'lastUpdated': FieldValue.serverTimestamp(),
    };

    try {
      await FirebaseFirestore.instance
          .collection('userAddresses')
          .doc(_userId)
          .set(addressData, SetOptions(merge: true));

      setState(() {
        _currentStep = CheckoutStep.payment;
        _animationController.reset();
        _animationController.forward();
      });
    } catch (e) {
      _showError('Failed to save address: $e');
    }
  }

  Future<void> _handlePaymentAndOrderSave() async {
    if (_product == null) {
      _showError('Product missing.');
      return;
    }
    if (_selectedPaymentMethod == null) {
      _showError('Select a payment method.');
      return;
    }

    if (_selectedPaymentMethod != 'Cash on Delivery' &&
        !_paymentFormKey.currentState!.validate())
      return;

    final double subtotal = _product!.price;
    final double taxAmount = subtotal * (_product!.tax / 100);
    final double totalPrice = subtotal + taxAmount;

    final String paymentStatus = _selectedPaymentMethod == 'Cash on Delivery'
        ? 'Pending COD Confirmation'
        : 'Order Confirmed (Payment Processing)';

    final orderData = {
      'userId': _userId,
      'shopkeeperId': _product!.shopkeeperUId.isNotEmpty
          ? _product!.shopkeeperUId
          : widget.shopkeeperUID,
      'productId': widget.productId,
      'productName': widget.productName,
      'totalAmount': totalPrice,
      'subtotal': subtotal,
      'taxRate': _product!.tax,
      'paymentMethod': _selectedPaymentMethod,
      'orderDate': FieldValue.serverTimestamp(),
      'status': paymentStatus,
      'shippingAddress': {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'state': _selectedState,
      },
    };

    try {
      final orderRef = await FirebaseFirestore.instance
          .collection('orders')
          .add(orderData);

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              orderId: orderRef.id,
              amount: totalPrice,
              status: paymentStatus,
              method: _selectedPaymentMethod!,
              product: _product!,
            ),
          ),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      _showError('Failed to place order: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _buildAnimatedField({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(position: _slideAnimation, child: child),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    String? hintText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.blue.shade50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      validator:
          validator ??
          (val) {
            if (val == null || val.trim().isEmpty) {
              return '$labelText is required';
            }
            return null;
          },
    );
  }

  Widget _buildCardForm() {
    return Column(
      children: [
        _buildTextField(
          controller: _cardNumberController,
          labelText: 'Card Number',
          hintText: 'xxxx xxxx xxxx xxxx',
          keyboardType: TextInputType.number,
          validator: (val) {
            if (val == null || val.length < 16) {
              return 'Enter valid card number';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _expiryController,
                labelText: 'Expiry (MM/YY)',
                hintText: 'MM/YY',
                validator: (val) {
                  if (val == null || !RegExp(r'^\d{2}\/\d{2}$').hasMatch(val)) {
                    return 'Invalid format';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                controller: _cvvController,
                labelText: 'CVV',
                hintText: 'xxx',
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.length != 3) {
                    return 'Invalid CVV';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUpiForm() {
    return _buildTextField(
      controller: _upiIdController,
      labelText: 'UPI ID',
      hintText: 'example@bankname',
      validator: (val) {
        if (val == null || !val.contains('@')) return 'Enter valid UPI ID';
        return null;
      },
    );
  }

  Widget _buildPaymentStep(double totalPrice) {
    return Form(
      key: _paymentFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Payment Method',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 20),
            child: ListTile(
              title: Text(
                'Product: ${widget.productName}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Total Payable: ₹${totalPrice.toStringAsFixed(2)}',
              ),
              trailing: const Icon(Icons.shopping_cart),
            ),
          ),
          ..._paymentMethods.map((method) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(_getPaymentIcon(method)),
                title: Text(method),
                trailing: Radio<String>(
                  value: method,
                  groupValue: _selectedPaymentMethod,
                  onChanged: (val) {
                    setState(() => _selectedPaymentMethod = val);
                  },
                ),
                onTap: () {
                  setState(() => _selectedPaymentMethod = method);
                },
              ),
            );
          }).toList(),
          if (_selectedPaymentMethod == 'Credit Card' ||
              _selectedPaymentMethod == 'Debit Card')
            _buildAnimatedField(child: _buildCardForm()),
          if (_selectedPaymentMethod == 'UPI')
            _buildAnimatedField(child: _buildUpiForm()),
          const SizedBox(height: 30),
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _selectedPaymentMethod != null
                      ? _handlePaymentAndOrderSave
                      : null,
                  icon: const Icon(Icons.account_balance_wallet),
                  label: Text(
                    'Pay Now - ₹${totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'Credit Card':
      case 'Debit Card':
        return Icons.credit_card;
      case 'UPI':
        return Icons.qr_code_2;
      case 'Cash on Delivery':
        return Icons.money;
      default:
        return Icons.payment;
    }
  }

  Widget _buildAddressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shipping Address',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        _buildAnimatedField(
          child: _buildTextField(
            controller: _nameController,
            labelText: 'Full Name',
          ),
        ),
        _buildAnimatedField(
          child: _buildTextField(
            controller: _phoneController,
            labelText: 'Phone Number',
            hintText: '10-digit number',
            keyboardType: TextInputType.phone,
            validator: (val) {
              if (val == null || val.length != 10) {
                return 'Enter valid phone number';
              }
              return null;
            },
          ),
        ),
        _buildAnimatedField(
          child: _buildTextField(
            controller: _addressController,
            labelText: 'Full Address',
            maxLines: 3,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedField(
                child: _buildTextField(
                  controller: _pincodeController,
                  labelText: 'Pincode',
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    if (val == null || val.length != 6) {
                      return 'Enter valid pincode';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedState,
                decoration: const InputDecoration(labelText: 'State'),
                items: _indianStates.map((s) {
                  return DropdownMenuItem(value: s, child: Text(s));
                }).toList(),
                onChanged: (val) => setState(() => _selectedState = val),
                validator: (val) => val == null ? 'Select state' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _handleAddressSubmit,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Proceed to Payment'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_product == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final subtotal = _product!.price;
    final taxAmount = subtotal * (_product!.tax / 100);
    final totalPrice = subtotal + taxAmount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentStep == CheckoutStep.address
              ? 'Shipping Details'
              : 'Payment Options',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep == CheckoutStep.payment) {
              setState(() {
                _currentStep = CheckoutStep.address;
                _animationController.reset();
                _animationController.forward();
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _addressFormKey,
          child: _currentStep == CheckoutStep.address
              ? _buildAddressStep()
              : _buildPaymentStep(totalPrice),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _upiIdController.dispose();
    super.dispose();
  }
}
