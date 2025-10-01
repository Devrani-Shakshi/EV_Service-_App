import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vehicalapp/screens/shopkeeper/ordermangaemnt.dart'; // Assuming this imports OrderManagementPage

class Orderlist extends StatefulWidget {
  const Orderlist({super.key});

  @override
  State<Orderlist> createState() => _OrderlistState();
}

class _OrderlistState extends State<Orderlist> {
  final String? _currentShopkeeperUid = FirebaseAuth.instance.currentUser?.uid;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (_currentShopkeeperUid == null) {
      _errorMessage = "Shopkeeper not logged in.";
    }
  }

  Widget _buildNoOrdersScreen(String message) {
    bool isError =
        message.contains('products listed') ||
        _errorMessage != null ||
        message.contains('Query Error');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isError
                  ? Icons.error_outline
                  : Icons.assignment_turned_in_outlined,
              size: 80,
              color: isError ? Colors.red.shade400 : Colors.blue.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: isError ? Colors.red : Colors.grey.shade700,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentShopkeeperUid == null || _errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            "Manage Orders",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.blueAccent),
        ),
        body: _buildNoOrdersScreen(
          _errorMessage ?? "Error: Shopkeeper not logged in.",
        ),
      );
    }
    print(_currentShopkeeperUid);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Delivered Orders", // Changed title to reflect the filter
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
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              // 💥 MODIFICATION: Filter by shopkeeperID AND status == 'Delivered' 💥
              .where('shopkeeperID', isEqualTo: _currentShopkeeperUid!)
              .where('status', isEqualTo: 'Delivered') // <-- NEW FILTER
              .snapshots(),
          builder: (context, orderSnapshot) {
            if (orderSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blueAccent),
              );
            }
            if (orderSnapshot.hasError) {
              return _buildNoOrdersScreen(
                "Query Error: ${orderSnapshot.error}",
              );
            }

            final orderDocs = orderSnapshot.data?.docs ?? [];
            if (orderDocs.isEmpty) {
              return _buildNoOrdersScreen(
                "No delivered orders found for your shop.",
              ); // Updated message
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              itemCount: orderDocs.length,
              itemBuilder: (context, index) {
                final orderDoc = orderDocs[index];
                final orderData = orderDoc.data() as Map<String, dynamic>;

                // --- SAFELY ACCESSING productName (FIX FOR LIST DISPLAY) ---
                final rawProductName = orderData['productName'];
                String productName = 'No Title';
                if (rawProductName is String) {
                  productName = rawProductName;
                } else if (rawProductName is Map<String, dynamic>) {
                  // Assuming the actual string is nested under a key like 'name'
                  productName =
                      rawProductName['name']?.toString() ?? 'Product Map';
                } else {
                  productName = 'No Title';
                }
                // -----------------------------------------------------------

                final orderId = orderDoc.id;
                final orderStatus = orderData['status'] ?? 'N/A';
                final productPrice =
                    orderData['totalAmount']?.toString() ?? 'N/A';
                final productCategory = orderData['category'] ?? 'N/A';

                // --- SAFELY ACCESSING vehicleType (FIX FOR LIST DISPLAY) ---
                final rawVehicleType = orderData['vehicleType'];
                String vehicleType = 'N/A';
                if (rawVehicleType is String) {
                  vehicleType = rawVehicleType;
                } else if (rawVehicleType is Map<String, dynamic>) {
                  // Assuming the actual string is nested under a key like 'type'
                  vehicleType = rawVehicleType['type']?.toString() ?? 'N/A';
                } else {
                  vehicleType = 'N/A';
                }
                // ----------------------------------------------------------

                String orderDate = 'N/A';
                if (orderData['orderDate'] is Timestamp) {
                  orderDate = (orderData['orderDate'] as Timestamp)
                      .toDate()
                      .toString()
                      .split(' ')[0];
                } else if (orderData['orderDate'] is String) {
                  orderDate = orderData['orderDate'].toString().split(' ')[0];
                }

                return InkWell(
                  // Disabled onTap for delivered list, as editing delivered orders is uncommon
                  // If you need to enable it, remove 'onTap: null' or uncomment the block below.
                  onTap: null,
                  /*
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderManagementPage(
                          orderDocId: orderDoc.id,
                          orderData: orderData, // Passing the original data map
                        ),
                      ),
                    );
                  },
                  */
                  borderRadius: BorderRadius.circular(15),
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          _getIconForVehicleType(vehicleType),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order: ${orderId.substring(0, 8)}...',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  productName,
                                  style: GoogleFonts.poppins(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildDetailRow(
                                  'Status:',
                                  orderStatus,
                                  _getStatusIcon(orderStatus),
                                ),
                                _buildDetailRow(
                                  'Price:',
                                  '₹$productPrice',
                                  Icons.monetization_on_outlined,
                                ),

                                _buildDetailRow(
                                  'Date:',
                                  orderDate,
                                  Icons.calendar_today_outlined,
                                ),
                              ],
                            ),
                          ),
                          // Edit icon removed/greyed out since this is a delivered list
                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'payment failed':
      case 'pending cod confirmation':
        return Icons.error_outline;
      case 'order confirmed (payment processing)':
      case 'processing':
        return Icons.access_time_filled;
      case 'shipped':
        return Icons.local_shipping;
      case 'delivered':
      case 'completed':
        return Icons.check_circle_outline;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label ',
            style: GoogleFonts.poppins(
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getIconForVehicleType(String type) {
    IconData iconData;
    Color iconColor;
    switch (type.toLowerCase()) {
      case 'car':
        iconData = Icons.directions_car_filled;
        iconColor = Colors.blue.shade800;
        break;
      case 'motorcycle':
      case 'bike':
        iconData = Icons.two_wheeler;
        iconColor = Colors.green.shade800;
        break;
      case 'truck':
      case 'heavy vehicle':
        iconData = Icons.local_shipping;
        iconColor = Colors.orange.shade800;
        break;
      case 'bus':
      case 'van':
        iconData = Icons.airport_shuttle;
        iconColor = Colors.purple.shade800;
        break;
      default:
        iconData = Icons.miscellaneous_services;
        iconColor = Colors.grey.shade600;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 30),
    );
  }
}
