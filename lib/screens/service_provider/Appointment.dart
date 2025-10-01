import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Assuming you have a standard 'users' collection with documents keyed by UID
// and containing 'name' and 'phone' fields.

class AppointmentRequest extends StatefulWidget {
  const AppointmentRequest({super.key});

  @override
  State<AppointmentRequest> createState() => _AppointmentRequestState();
}

class _AppointmentRequestState extends State<AppointmentRequest> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Accepted Requests 🛠️",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue.shade700,
        elevation: 0, // Make app bar flat for modern look
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("acceptedRequests")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No accepted requests found.",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16), // Increased padding
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                elevation: 4, // Slightly less elevation for modern feel
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12), // Softer corners
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.blue.shade50, // Lighter background
                    child: Icon(
                      Icons.directions_car_filled, // Slightly better icon
                      size: 30,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  title: Text(
                    data["company"] ?? "Unknown Company",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700, // Bolder title
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        "Model: ${data["model_name"] ?? "N/A"}",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Status: ${data["status"] ?? "pending"}",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: data["status"] == "completed"
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                  trailing: Icon(
                    Icons.chevron_right, // Used chevron right for better arrow
                    color: Colors.blue.shade500,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailsScreen(
                          requestId: doc.id,
                          requestData: data,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------
// UPDATED ORDER DETAILS SCREEN
// -------------------------------------------------------------

class OrderDetailsScreen extends StatefulWidget {
  final String requestId;
  final Map<String, dynamic> requestData;

  const OrderDetailsScreen({
    super.key,
    required this.requestId,
    required this.requestData,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late String selectedStatus;

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.requestData["status"] ?? "pending";
  }

  Future<void> _updateStatus(String newStatus) async {
    await FirebaseFirestore.instance
        .collection("acceptedRequests")
        .doc(widget.requestId)
        .update({"status": newStatus});
    if (mounted) {
      // Update local state immediately after successful Firebase update
      setState(() {
        selectedStatus = newStatus;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("✅ Status updated to $newStatus")));
    }
  }

  // Helper method to fetch user data based on user_id
  Stream<DocumentSnapshot> _getUserStream(String userId) {
    // Assuming user details are stored in a 'users' collection keyed by UID
    return FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .snapshots();
  }

  // ENHANCED Info Tile
  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue.shade600, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ENHANCED Contact Tile
  Widget _buildContactTile(
    IconData icon,
    String label,
    String value, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 3, // Higher elevation to emphasize action
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.green.shade700, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "$label: ${value.length > 25 ? "${value.substring(0, 22)}..." : value}", // Truncate long names/numbers
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade800,
                  ),
                ),
              ),
              Icon(Icons.call, color: Colors.green.shade500),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.requestData;
    // Safely extract the user_id, ensuring it is a String if present.
    final String? userId = data['user_id'] as String?;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Order Details 📋",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blue.shade700,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade700, Colors.blue.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.car_rental, color: Colors.white, size: 35),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data["company"] ?? "Unknown Company",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Model: ${data["model_name"] ?? 'N/A'}",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            /// Contact Information Section (NEW)
            const Text(
              "Customer Contact",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const Divider(color: Colors.grey),
            ...(userId != null
                ? [_buildUserContactSection(userId), const SizedBox(height: 25)]
                : []),

            /// Details Section Header
            const Text(
              "Request Details",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const Divider(color: Colors.grey),

            /// Details Section
            _buildInfoTile(
              Icons.build_circle,
              "Problem Description",
              data['problem'] ?? 'N/A',
            ),
            _buildInfoTile(
              Icons.directions,
              "Service Location",
              data['location'] ?? 'N/A',
            ),
            _buildInfoTile(
              Icons.two_wheeler,
              "Vehicle Type",
              data['vehicle_type'] ?? 'N/A',
            ),
            _buildInfoTile(
              Icons.design_services,
              "Service Type",
              data['service_type'] ?? 'N/A',
            ),
            _buildInfoTile(
              Icons.card_membership,
              "Membership",
              data['membership'] ?? 'N/A',
            ),
            _buildInfoTile(
              Icons.calendar_today,
              "Years of Purchase",
              data['years_of_purchase'] ?? 'N/A',
            ),
            _buildInfoTile(
              Icons.confirmation_number,
              "Order ID",
              data['order_id'] ?? 'N/A',
            ),

            const SizedBox(height: 30),

            /// Status Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.update, color: Colors.orange.shade700),
                  const SizedBox(width: 15),
                  const Text(
                    "Current Status: ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedStatus,
                      underline: const SizedBox(),
                      dropdownColor: Colors.blue.shade50,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Colors.orange.shade700,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: "accepted",
                          child: Text("✅ Accepted"),
                        ),
                        DropdownMenuItem(
                          value: "pending",
                          child: Text("⏳ Pending"),
                        ),
                        DropdownMenuItem(
                          value: "completed",
                          child: Text("✔ Completed"),
                        ),
                        DropdownMenuItem(
                          value: "on the way",
                          child: Text("🚚 On the Way"),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _updateStatus(value);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget to display user contact info (fetched via StreamBuilder)
  Widget _buildUserContactSection(String userId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _getUserStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(
            child: Text(
              "❌ User details not found.",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
          );
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;
        final userName = userData['name'] ?? 'N/A';
        final userPhone = userData['phone'] ?? 'N/A';

        return Column(
          children: [
            // Name Tile
            _buildContactTile(
              Icons.person,
              "Customer Name",
              userName,
              onTap: () {
                // Navigate to user profile or chat
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Future: Navigate to Customer Profile"),
                  ),
                );
              },
            ),
            // Phone Tile (with action to call)
            _buildContactTile(
              Icons.phone,
              "Customer Phone",
              userPhone,
              onTap: () {
                // In a real app, use 'url_launcher' to make a direct phone call.
                if (userPhone != 'N/A' && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("📞 Simulating calling $userPhone")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}
