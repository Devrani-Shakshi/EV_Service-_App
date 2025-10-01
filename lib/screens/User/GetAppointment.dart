import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class Getappointment extends StatefulWidget {
  // 1. Add final field for current user ID
  final String currentUserId;

  // 2. Update constructor to require currentUserId
  const Getappointment({super.key, required this.currentUserId});

  @override
  State<Getappointment> createState() => _GetappointmentState();
}

class _GetappointmentState extends State<Getappointment> {
  final TextEditingController _searchController = TextEditingController();
  List<DocumentSnapshot> _allDocs = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {}); // rebuild when search query changes
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Appointments",
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blueAccent),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search appointments...",
                prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlue.shade50, Colors.lightBlue.shade100],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        // 3. Use the currentUserId in the stream query
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('appointments')
              // Assuming your Firestore documents have a field named 'userId'
              .where('userId', isEqualTo: widget.currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blueAccent),
              );
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            _allDocs = snapshot.data?.docs ?? [];

            // ✅ filter based on search query
            final query = _searchController.text.toLowerCase();
            List<DocumentSnapshot> visibleDocs;
            if (query.isEmpty) {
              visibleDocs = _allDocs;
            } else {
              visibleDocs = _allDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final model = (data['model_name'] ?? '')
                    .toString()
                    .toLowerCase();
                final problem = (data['problem'] ?? '')
                    .toString()
                    .toLowerCase();
                final serviceType = (data['service_type'] ?? '')
                    .toString()
                    .toLowerCase();
                final status = (data['status'] ?? '').toString().toLowerCase();
                return model.contains(query) ||
                    problem.contains(query) ||
                    serviceType.contains(query) ||
                    status.contains(query);
              }).toList();
            }

            if (visibleDocs.isEmpty) {
              return _emptyView();
            }

            // ✅ Group by date
            final grouped = <String, List<DocumentSnapshot>>{};
            for (var doc in visibleDocs) {
              final data = doc.data() as Map<String, dynamic>;
              final rawDate = data['appointment_date'];
              String dateKey;

              if (rawDate is Timestamp) {
                dateKey = DateFormat("yyyy-MM-dd").format(rawDate.toDate());
              } else {
                dateKey = rawDate?.toString() ?? "Unknown";
              }

              grouped.putIfAbsent(dateKey, () => []).add(doc);
            }

            final sortedDates = grouped.keys.toList()..sort();

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedDates.length,
              itemBuilder: (context, index) {
                final dateKey = sortedDates[index];
                final docs = grouped[dateKey]!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDateHeader(dateKey),
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...docs.map((doc) => _buildAppointmentCard(doc)),
                    const SizedBox(height: 16),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// Empty state
  Widget _emptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "No appointments found.",
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 18),
          ),
        ],
      ),
    );
  }

  /// Appointment Card
  Widget _buildAppointmentCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final model = data['model_name'] ?? 'N/A';
    final problem = data['problem'] ?? 'N/A';
    final date = data['appointment_date'];
    final serviceType = data['service_type'] ?? 'N/A';
    final status = (data['status'] ?? 'N/A').toString();
    final vehicle = data['vehicle_type'] ?? 'N/A';
    final years = data['years_of_purchase']?.toString() ?? 'N/A';

    final formattedDate = date is Timestamp
        ? DateFormat("dd MMM yyyy").format(date.toDate())
        : date.toString();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blue.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _getIconForVehicleType(vehicle),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    model,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    problem,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.date_range, formattedDate),
                  _buildDetailRow(Icons.build_circle_outlined, serviceType),
                  Row(
                    children: [
                      const Icon(
                        Icons.pending_actions,
                        size: 16,
                        color: Colors.blueAccent,
                      ),
                      const SizedBox(width: 6),
                      Chip(
                        label: Text(
                          status,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: _getStatusColor(status),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  _buildDetailRow(Icons.history, "$years years used"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Info Row
  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blueAccent),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  /// Status Colors
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "completed":
        return Colors.green;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  /// Vehicle Type Icons
  Widget _getIconForVehicleType(String type) {
    switch (type.toLowerCase()) {
      case 'car':
        return _circleIcon(Icons.directions_car, Colors.blue.shade800);
      case 'bike':
      case 'motorcycle':
        return _circleIcon(Icons.two_wheeler, Colors.green.shade800);
      case 'truck':
        return _circleIcon(Icons.local_shipping, Colors.orange.shade800);
      case 'bus':
        return _circleIcon(Icons.airport_shuttle, Colors.purple.shade800);
      default:
        return _circleIcon(Icons.miscellaneous_services, Colors.grey.shade600);
    }
  }

  Widget _circleIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.15),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }

  /// Date Header
  String _formatDateHeader(String dateKey) {
    try {
      final parsed = DateTime.parse(dateKey);
      final today = DateTime.now();
      if (parsed.year == today.year &&
          parsed.month == today.month &&
          parsed.day == today.day) {
        return "Today (${DateFormat("dd MMM yyyy").format(parsed)})";
      }
      return DateFormat("EEEE, dd MMM yyyy").format(parsed);
    } catch (e) {
      return dateKey;
    }
  }
}
