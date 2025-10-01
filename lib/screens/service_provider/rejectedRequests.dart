import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// The main screen to display the list of rejected requests
class RejectedRequestsScreen extends StatefulWidget {
  const RejectedRequestsScreen({super.key});

  @override
  State<RejectedRequestsScreen> createState() => _RejectedRequestsScreenState();
}

class _RejectedRequestsScreenState extends State<RejectedRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        // Corrected title to reflect the content
        title: const Text("❌ Rejected Requests"),
        backgroundColor: Colors.red.shade700, // Changed color for rejected list
        elevation: 4,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Streaming from the correct collection: "rejectedRequests"
        stream: FirebaseFirestore.instance
            .collection("rejectedRequests")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No rejected requests found.",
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
              // Safe cast for Firestore data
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
                    backgroundColor: Colors.red.shade100, // Changed color
                    child: const Icon(
                      Icons.block, // Icon for rejected
                      size: 30,
                      color: Colors.red,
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
                    Icons.visibility, // Icon to indicate viewing details
                    color: Colors.red,
                  ),
                  onTap: () {
                    // Navigate to the new RejectedDetailsScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RejectedDetailsScreen(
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

// -----------------------------------------------------------------------------

// New screen to display the details of a rejected request
class RejectedDetailsScreen extends StatelessWidget {
  final String requestId;
  final Map<String, dynamic> requestData;

  const RejectedDetailsScreen({
    super.key,
    required this.requestId,
    required this.requestData,
  });

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.red.shade700, size: 24),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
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

  @override
  Widget build(BuildContext context) {
    final data = requestData;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("❌ Rejected Request Details"),
        backgroundColor: Colors.red.shade700,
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
                  colors: [Colors.red.shade700, Colors.red.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Request Status: REJECTED",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// Details Section - Now using the Card-based builder
            _buildInfoCard(Icons.confirmation_number, "Request ID", requestId),
            _buildInfoCard(Icons.build, "Problem", data['problem'] ?? 'N/A'),
            _buildInfoCard(
              Icons.location_on,
              "Location",
              data['location'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.two_wheeler,
              "Vehicle Type",
              data['vehicle_type'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.design_services,
              "Service Type",
              data['service_type'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.card_membership,
              "Membership",
              data['membership'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.calendar_today,
              "Years of Purchase",
              data['years_of_purchase'] ?? 'N/A',
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// The OrderDetailsScreen is preserved here for completeness but is not used
// by the new RejectedRequestsScreen, which now uses RejectedDetailsScreen.
// If you want to use the original OrderDetailsScreen, you'll need to
// define the 'OrderDetailsScreen' and its State class.
// For a clean implementation, I've commented it out and provided the new class.

/*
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
    // NOTE: This part updates 'acceptedRequests', not 'rejectedRequests'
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
                Icons.location_on, "Location", data['location'] ?? 'N/A'),
            _buildInfoTile(Icons.two_wheeler, "Vehicle Type",
                data['vehicle_type'] ?? 'N/A'),
            _buildInfoTile(Icons.design_services, "Service Type",
                data['service_type'] ?? 'N/A'),
            _buildInfoTile(
                Icons.card_membership, "Membership", data['membership'] ?? 'N/A'),
            _buildInfoTile(Icons.calendar_today, "Years of Purchase",
                data['years_of_purchase'] ?? 'N/A'),
            _buildInfoTile(
                Icons.confirmation_number, "Order ID", data['order_id'] ?? 'N/A'),

            const SizedBox(height: 25),

            /// Status Dropdown
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
*/
