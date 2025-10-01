import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _companyController = TextEditingController();
  final _modelController = TextEditingController();
  final _priceController = TextEditingController();
  final _taxController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategory;
  String? _selectedVehicleType;
  bool _wholesaleAvailable = false;
  bool _isAddingProduct = false;

  final List<String> _categories = [
    'Engine Parts',
    'Body Parts',
    'Electrical Parts',
    'Braking System',
    'Suspension',
    'EV',
  ];

  final List<String> _vehicleTypes = ['Bike', 'Car', 'Truck', 'Bus'];

  Future<void> _addProduct() async {
    // 1. Get the current user's UID
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      // Handle the case where the user is not signed in
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: User not signed in. Please log in.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Get the UID
    final String shopkeeperUid = currentUser.uid;

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isAddingProduct = true;
      });
      try {
        final newProductRef = FirebaseFirestore.instance
            .collection('products')
            .doc();
        final docId = newProductRef.id;
        await FirebaseFirestore.instance.collection('products').add({
          'productID': docId,
          'productName': _productNameController.text.trim(),
          'company': _companyController.text.trim(),
          'model': _modelController.text.trim(),
          'price': double.tryParse(_priceController.text) ?? 0.0,
          'category': _selectedCategory,
          'description': _descriptionController.text.trim(),
          'tax': double.tryParse(_taxController.text) ?? 0.0,
          'vehicleType': _selectedVehicleType,
          'wholesaleAvailable': _wholesaleAvailable,
          'shopkeeperUID': shopkeeperUid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Success feedback and cleanup
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product added successfully! 🎉'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _productNameController.clear();
        _companyController.clear();
        _modelController.clear();
        _priceController.clear();
        _taxController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedCategory = null;
          _selectedVehicleType = null;
          _wholesaleAvailable = false;
        });
      } catch (e) {
        // Error handling
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add product: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        setState(() {
          _isAddingProduct = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Product",
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 96, 195, 237),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blueAccent),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlue.shade50, Colors.lightBlue.shade200],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Card(
              color: const Color.fromARGB(255, 166, 230, 236),
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.white, width: 0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Product Details',
                        style: GoogleFonts.poppins(
                          color: Colors.black87,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        _productNameController,
                        'Product Name',
                        icon: Icons.edit_note,
                      ),
                      _buildTextField(
                        _companyController,
                        'Company',
                        icon: Icons.business,
                      ),
                      _buildTextField(
                        _modelController,
                        'Model',
                        icon: Icons.model_training,
                      ),
                      _buildDropdownField(
                        'Category',
                        _categories,
                        _selectedCategory,
                        (String? newValue) {
                          setState(() {
                            _selectedCategory = newValue;
                          });
                        },
                        icon: Icons.category,
                      ),
                      _buildDropdownField(
                        'Vehicle Type',
                        _vehicleTypes,
                        _selectedVehicleType,
                        (String? newValue) {
                          setState(() {
                            _selectedVehicleType = newValue;
                          });
                        },
                        icon: Icons.directions_car,
                      ),
                      _buildNumericTextField(
                        _priceController,
                        'Price (in ₹)',
                        icon: Icons.currency_rupee,
                      ),
                      _buildNumericTextField(
                        _taxController,
                        'Tax (in %)',
                        icon: Icons.local_offer,
                      ),
                      _buildTextField(
                        _descriptionController,
                        'Description',
                        maxLines: 4,
                        icon: Icons.description,
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: SwitchListTile(
                          title: const Text(
                            'Wholesale Available',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                          value: _wholesaleAvailable,
                          onChanged: (bool value) =>
                              setState(() => _wholesaleAvailable = value),
                          activeColor: Colors.green,
                          inactiveThumbColor: Colors.grey,
                          secondary: const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        onPressed: _isAddingProduct ? null : _addProduct,
                        icon: _isAddingProduct
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Color.fromARGB(255, 11, 11, 11),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.add,
                                color: Color.fromARGB(255, 14, 13, 13),
                              ),
                        label: Text(
                          _isAddingProduct
                              ? 'Adding Product...'
                              : 'Add Product',
                          style: GoogleFonts.poppins(
                            color: const Color.fromARGB(255, 12, 12, 12),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            94,
                            194,
                            248,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                          shadowColor: Colors.blueAccent.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    int? maxLines = 1,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.blueAccent)
              : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2.0),
          ),
        ),
        maxLines: maxLines,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildNumericTextField(
    TextEditingController controller,
    String label, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.blueAccent)
              : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2.0),
          ),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
        ],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          if (double.tryParse(value) == null) {
            return 'Please enter a valid number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    List<String> items,
    String? selectedValue,
    ValueChanged<String?> onChanged, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 16),
        dropdownColor: Colors.white,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.blueAccent)
              : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2.0),
          ),
        ),
        value: selectedValue,
        items: items.map((String value) {
          return DropdownMenuItem<String>(value: value, child: Text(value));
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a $label';
          }
          return null;
        },
      ),
    );
  }
}
