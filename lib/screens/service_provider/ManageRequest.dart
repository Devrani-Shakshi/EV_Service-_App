import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Managerequest extends StatefulWidget {
  const Managerequest({super.key});

  @override
  State<Managerequest> createState() => _ManagerequestState();
}

class _ManagerequestState extends State<Managerequest> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        // The title should be updated to reflect the filter
        title: const Text("✔ Completed Requests"),
        backgroundColor: Colors.blue.shade700,
        elevation: 4,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("acceptedRequests")
            // ADDED FILTER: Only fetch documents where 'status' is 'completed'
            .where("status", isEqualTo: "completed")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No completed requests found.", // Updated text
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                elevation: 6,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(
                      Icons.directions_car,
                      size: 30,
                      color: Colors.blue,
                    ),
                  ),
                  title: Text(
                    data["company"] ?? "Unknown Company",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(
                    "Model: ${data["model_name"] ?? "N/A"}",
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.blue,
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("✅ Status updated to $newStatus")));
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade800),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "$label: $value",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.requestData;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("📋 Order Details"),
        backgroundColor: Colors.blue.shade700,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade700, Colors.blue.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data["company"] ?? "Unknown Company",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Model: ${data["model_name"] ?? 'N/A'}",
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// Details Section
            _buildInfoTile(Icons.build, "Problem", data['problem'] ?? 'N/A'),
            _buildInfoTile(
              Icons.location_on,
              "Location",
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

            const SizedBox(height: 25),

            /// Status Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text(
                    "Update Status: ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: selectedStatus,
                    underline: const SizedBox(),
                    dropdownColor: Colors.blue.shade50,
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
                        setState(() => selectedStatus = value);
                        _updateStatus(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
