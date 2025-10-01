import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductEditPage extends StatefulWidget {
  final String productDocId;
  final Map<String, dynamic> productData;

  const ProductEditPage({
    super.key,
    required this.productDocId,
    required this.productData,
  });

  @override
  State<ProductEditPage> createState() => _ProductEditPageState();
}

class _ProductEditPageState extends State<ProductEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _productNameController;
  late final TextEditingController _companyController;
  late final TextEditingController _modelController;
  late final TextEditingController _priceController;
  late final TextEditingController _taxController;
  late final TextEditingController _descriptionController;

  late String? _selectedCategory;
  late String? _selectedVehicleType;
  late bool _wholesaleAvailable;
  bool _isUpdating = false;
  bool _isDeleting = false;

  final List<String> _categories = [
    'Engine Parts',
    'Body Parts',
    'Electrical Parts',
    'Braking System',
    'Suspension',
    'EV',
  ];

  final List<String> _vehicleTypes = ['Bike', 'Car', 'Truck', 'Bus'];

  @override
  void initState() {
    super.initState();
    _productNameController = TextEditingController(
      text: widget.productData['productName'],
    );
    _companyController = TextEditingController(
      text: widget.productData['company'],
    );
    _modelController = TextEditingController(text: widget.productData['model']);
    _priceController = TextEditingController(
      text: widget.productData['price']?.toString(),
    );
    _taxController = TextEditingController(
      text: widget.productData['tax']?.toString(),
    );
    _descriptionController = TextEditingController(
      text: widget.productData['description'],
    );
    _selectedCategory = widget.productData['category'];
    _selectedVehicleType = widget.productData['vehicleType'];
    _wholesaleAvailable = widget.productData['wholesaleAvailable'] ?? false;
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isUpdating = true;
      });
      try {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(widget.productDocId)
            .update({
              'company': _companyController.text.trim(),
              'productName': _productNameController.text.trim(),
              'model': _modelController.text.trim(),
              'price': double.tryParse(_priceController.text) ?? 0.0,
              'category': _selectedCategory,
              'description': _descriptionController.text.trim(),
              'tax': double.tryParse(_taxController.text) ?? 0.0,
              'vehicleType': _selectedVehicleType,
              'wholesaleAvailable': _wholesaleAvailable,
            });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product updated successfully! 🎉'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update product: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _deleteProduct() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            'Confirm Delete',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this product? This action cannot be undone.',
            style: TextStyle(color: Colors.grey),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        _isDeleting = true;
      });
      try {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(widget.productDocId)
            .delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product deleted successfully! 🗑️'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete product: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Product",
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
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
              color: Colors.white,
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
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
                        'Edit Product Details',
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
                      SwitchListTile(
                        title: const Text(
                          'Wholesale Available',
                          style: TextStyle(color: Colors.black87, fontSize: 16),
                        ),
                        value: _wholesaleAvailable,
                        onChanged: (bool value) =>
                            setState(() => _wholesaleAvailable = value),
                        activeColor: Colors.green,
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.grey.shade300,
                        secondary: const Icon(
                          Icons.shopping_bag_outlined,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              onPressed: _isUpdating ? () {} : _updateProduct,
                              label: _isUpdating ? 'Updating...' : 'Update',
                              icon: _isUpdating ? null : Icons.save,
                              color: Colors.blueAccent,
                              textColor: Colors.white,
                              isUpdating: _isUpdating,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionButton(
                              onPressed: _isDeleting ? () {} : _deleteProduct,
                              label: _isDeleting ? 'Deleting...' : 'Delete',
                              icon: _isDeleting ? null : Icons.delete,
                              color: Colors.redAccent,
                              textColor: Colors.white,
                              isDeleting: _isDeleting,
                            ),
                          ),
                        ],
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

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required String label,
    IconData? icon,
    required Color color,
    required Color textColor,
    bool isUpdating = false,
    bool isDeleting = false,
  }) {
    return ElevatedButton.icon(
      onPressed: (isUpdating || isDeleting) ? null : onPressed,
      icon: (isUpdating || isDeleting)
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Icon(icon, color: textColor),
      label: Text(
        label,
        style: GoogleFonts.poppins(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 5,
      ),
    );
  }
}
