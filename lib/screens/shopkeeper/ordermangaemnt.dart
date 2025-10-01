import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderManagementPage extends StatefulWidget {
  final String orderDocId;
  final Map<String, dynamic> orderData;

  const OrderManagementPage({
    super.key,
    required this.orderDocId,
    required this.orderData,
  });

  @override
  State<OrderManagementPage> createState() => _OrderManagementPageState();
}

class _OrderManagementPageState extends State<OrderManagementPage> {
  // Safe String variables to hold parsed data
  late String _orderIdDisplay;
  late String _productName;
  late String _vehicleType;
  late String _orderStatus;
  late String _totalAmount;
  late String _orderDate;
  late Map<String, dynamic> _shippingAddress;

  // Status management
  String? _newStatus;
  late DocumentReference _orderRef;

  // --- Initial Data Parsing ---
  @override
  void initState() {
    super.initState();

    _orderRef = FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderDocId);

    // Core Data
    _orderIdDisplay = widget.orderDocId.substring(0, 10);
    _orderStatus = widget.orderData['status']?.toString() ?? 'Pending';
    _newStatus = _orderStatus;
    _totalAmount = widget.orderData['totalAmount']?.toString() ?? 'N/A';

    // 💥 FIX: SAFELY EXTRACT NESTED FIELDS 💥
    // Safely extract productName
    final rawProductName = widget.orderData['productName'];
    if (rawProductName is String) {
      _productName = rawProductName;
    } else if (rawProductName is Map<String, dynamic>) {
      // Assuming 'name' sub-key if it's a map
      _productName = rawProductName['name']?.toString() ?? 'Product Map Error';
    } else {
      _productName = 'Product Name N/A';
    }

    // Safely extract vehicleType (adjust sub-key if needed)
    final rawVehicleType = widget.orderData['vehicleType'];
    if (rawVehicleType is String) {
      _vehicleType = rawVehicleType;
    } else if (rawVehicleType is Map<String, dynamic>) {
      _vehicleType = rawVehicleType['type']?.toString() ?? 'Vehicle Type N/A';
    } else {
      _vehicleType = 'N/A';
    }

    // Safely extract and format order date
    _orderDate = 'N/A';
    final orderDateData = widget.orderData['orderDate'];
    if (orderDateData is Timestamp) {
      _orderDate = orderDateData.toDate().toString().split(' ')[0];
    } else if (orderDateData is String) {
      _orderDate = orderDateData.split(' ')[0];
    }

    // Safely extract shippingAddress map
    final rawShippingAddress = widget.orderData['shippingAddress'];
    _shippingAddress = (rawShippingAddress is Map<String, dynamic>)
        ? rawShippingAddress
        : {};
  }

  // Helper method to build a detail row with icons
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Colors.grey.shade700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Helper to get status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green.shade600;
      case 'shipped':
        return Colors.blue.shade600;
      case 'processing':
        return Colors.orange.shade600;
      case 'cancelled':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  // --- Logic to update the order status and navigate back ---
  Future<void> _updateOrderStatus(String newStatus) async {
    try {
      await _orderRef.update({'status': newStatus});

      // Update local state for immediate feedback
      setState(() {
        _orderStatus = newStatus;
      });

      // Show confirmation message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order $_orderIdDisplay status updated to $newStatus. Refreshing list...',
            style: GoogleFonts.poppins(),
          ),
          duration: const Duration(seconds: 2), // Short duration before popping
        ),
      );

      // 🚀 Action: Navigate back to the previous page (Manageorder)
      // The Manageorder page's StreamBuilder will automatically update the list.
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error updating status: $e',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
    }
  }

  // --- UI Build ---
  @override
  Widget build(BuildContext context) {
    final List<String> statusOptions = [
      'Pending',
      'Processing',
      'Shipped',
      'Delivered',
      'Cancelled',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Manage Order",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.blueAccent),
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey.shade50,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Card: Order Summary & Current Status ---
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #$_orderIdDisplay',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                _orderStatus,
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              _orderStatus,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(_orderStatus),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, thickness: 1),
                      _buildDetailRow(
                        Icons.shopping_bag_outlined,
                        'Product',
                        _productName,
                      ),
                      _buildDetailRow(
                        Icons.attach_money,
                        'Total Amount',
                        '₹$_totalAmount',
                      ),
                      _buildDetailRow(
                        Icons.calendar_today,
                        'Date Placed',
                        _orderDate,
                      ),

                      _buildDetailRow(
                        Icons.payment,
                        'Payment',
                        widget.orderData['paymentMethod']?.toString() ?? 'N/A',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- Shipping Address Card ---
              Text(
                "Delivery Details",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        Icons.person,
                        'Recipient',
                        _shippingAddress['name']?.toString() ?? 'N/A',
                      ),
                      _buildDetailRow(
                        Icons.phone,
                        'Phone',
                        _shippingAddress['phone']?.toString() ?? 'N/A',
                      ),
                      _buildDetailRow(
                        Icons.location_on,
                        'Address',
                        _shippingAddress['address']?.toString() ?? 'N/A',
                      ),
                      _buildDetailRow(
                        Icons.location_city,
                        'Pincode',
                        _shippingAddress['pincode']?.toString() ?? 'N/A',
                      ),
                      _buildDetailRow(
                        Icons.public,
                        'State',
                        _shippingAddress['state']?.toString() ?? 'N/A',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- Status Update Section Card ---
              Text(
                "Order Actions",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Update Status to:",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blueAccent),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _newStatus,
                            isExpanded: true,
                            hint: Text(
                              'Select New Status',
                              style: GoogleFonts.poppins(),
                            ),
                            items: statusOptions.map((String status) {
                              return DropdownMenuItem<String>(
                                value: status,
                                child: Text(
                                  status,
                                  style: GoogleFonts.poppins(
                                    color: _getStatusColor(status),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                _newStatus = newValue;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _newStatus != null && _newStatus != _orderStatus
                              ? () => _updateOrderStatus(_newStatus!)
                              : null,
                          icon: const Icon(
                            Icons.check_circle_outline,
                            size: 20,
                          ),
                          label: Text(
                            "Confirm Status Change",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
