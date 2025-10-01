import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
// -------------------------------------------------------------
// APPOINTMENT LIST SCREEN
// -------------------------------------------------------------

class AppointmentList extends StatefulWidget {
  const AppointmentList({super.key});

  @override
  State<AppointmentList> createState() => _AppointmentListState();
}

class _AppointmentListState extends State<AppointmentList> {
  // Helper to format the timestamp

  // Corrected: Uses MaterialColor type for 'color' and 'baseColor'
  // to resolve the '[]' operator issue.
  Map<String, dynamic> _getCalculatedStatus(
    String currentStatus,
    String appointmentDateString,
  ) {
    // Statuses that shouldn't be overridden by the date check
    if ([
      'COMPLETED',
      'REJECTED',
      'POSTPONED',
    ].contains(currentStatus.toUpperCase())) {
      // Explicitly declare as MaterialColor
      MaterialColor color = Colors.orange;
      if (currentStatus.toUpperCase() == 'COMPLETED') color = Colors.green;
      if (currentStatus.toUpperCase() == 'REJECTED') color = Colors.red;

      return {
        'status': currentStatus.toUpperCase(),
        // Now valid because 'color' is a MaterialColor
        'color': color[100]!,
        'textColor': color[700]!,
      };
    }

    try {
      final dateParts = appointmentDateString.split('-');
      final appointmentDate = DateTime(
        int.parse(dateParts[2]), // Year
        int.parse(dateParts[1]), // Month
        int.parse(dateParts[0]), // Day
      );

      final today = DateTime.now();
      final comparisonDate = DateTime(today.year, today.month, today.day);

      // Check if the date has passed
      if (appointmentDate.isBefore(comparisonDate)) {
        return {
          'status': 'COMPLETED (DUE)',
          // Colors.grey is a MaterialColor, so this syntax is fine
          'color': Colors.grey[300]!,
          'textColor': Colors.grey[700]!,
        };
      }
    } catch (e) {
      debugPrint("Date Parsing Error: $e for date: $appointmentDateString");
    }

    // Default (If date is in the future or today)
    // Explicitly declare as MaterialColor
    MaterialColor baseColor = currentStatus.toLowerCase() == 'scheduled'
        ? Colors.indigo
        : Colors.orange;

    return {
      'status': currentStatus.toUpperCase(),
      // Now valid because 'baseColor' is a MaterialColor
      'color': baseColor[100]!,
      'textColor': baseColor[700]!,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "📅 All Appointments",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo.shade700,
        elevation: 4,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("appointments")
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No appointments found.",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }

          final appointments = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final doc = appointments[index];
              final data = doc.data() as Map<String, dynamic>;

              final modelName = data["model_name"] ?? "N/A Model";
              final vehicleType = data["vehicle_type"] ?? "N/A Vehicle";
              final problem = data["problem"] ?? "No details";
              final scheduledDate = data["appointment_date"] ?? "N/A";
              final currentStatus = data["status"] ?? "pending";

              // APPLY NEW STATUS LOGIC
              final statusInfo = _getCalculatedStatus(
                currentStatus,
                scheduledDate,
              );
              final status = statusInfo['status'];
              final statusColor = statusInfo['color'];
              final statusTextColor = statusInfo['textColor'];

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.indigo.shade100,
                    child: Icon(
                      vehicleType.toLowerCase() == "bike"
                          ? Icons.two_wheeler
                          : Icons.directions_car_filled,
                      size: 30,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                  title: Text(
                    modelName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        "Type: $vehicleType - $scheduledDate",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      Text(
                        "Problem: $problem",
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: statusTextColor,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AppointmentDetailsScreen(
                          appointmentId: doc.id,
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
// APPOINTMENT DETAILS SCREEN
// -------------------------------------------------------------

class AppointmentDetailsScreen extends StatelessWidget {
  final String appointmentId;
  final Map<String, dynamic> requestData;

  const AppointmentDetailsScreen({
    super.key,
    required this.appointmentId,
    required this.requestData,
  });

  // Helper method to build a card for single info item
  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.indigo.shade700, size: 22),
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
                      fontWeight: FontWeight.w500,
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

  // Helper to format Timestamp or String date fields
  String _formatField(dynamic field) {
    if (field is Timestamp) {
      return DateFormat('dd MMM yyyy, hh:mm a').format(field.toDate());
    }
    return field?.toString() ?? 'N/A';
  }

  // Corrected: Uses MaterialColor type for 'color' and 'baseColor'
  Map<String, dynamic> _getCalculatedStatus(
    String currentStatus,
    String appointmentDateString,
  ) {
    if ([
      'COMPLETED',
      'REJECTED',
      'POSTPONED',
    ].contains(currentStatus.toUpperCase())) {
      // Explicitly declare as MaterialColor
      MaterialColor color = Colors.orange;
      if (currentStatus.toUpperCase() == 'COMPLETED') color = Colors.green;
      if (currentStatus.toUpperCase() == 'REJECTED') color = Colors.red;
      return {
        'status': currentStatus.toUpperCase(),
        // Now valid because 'color' is a MaterialColor
        'textColor': color[700]!,
      };
    }

    try {
      final dateParts = appointmentDateString.split('-');
      final appointmentDate = DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
      );

      final today = DateTime.now();
      final comparisonDate = DateTime(today.year, today.month, today.day);

      if (appointmentDate.isBefore(comparisonDate)) {
        return {'status': 'COMPLETED (DUE)', 'textColor': Colors.grey.shade700};
      }
    } catch (e) {
      debugPrint("Date Parsing Error: $e for date: $appointmentDateString");
    }

    // Default
    // Explicitly declare as MaterialColor
    MaterialColor baseColor = currentStatus.toLowerCase() == 'scheduled'
        ? Colors.indigo
        : Colors.orange;

    return {
      'status': currentStatus.toUpperCase(),
      // Now valid because 'baseColor' is a MaterialColor
      'textColor': baseColor[700]!,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = requestData;
    final scheduledDate = data["appointment_date"] ?? "N/A";
    final currentStatus = data["status"] ?? "pending";

    // APPLY NEW STATUS LOGIC FOR HEADER
    final statusInfo = _getCalculatedStatus(currentStatus, scheduledDate);
    final displayStatus = statusInfo['status'];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Appointment Details 📝",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo.shade700,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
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
                  colors: [Colors.indigo.shade700, Colors.indigo.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Status: $displayStatus",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data["model_name"] ?? "Unknown Model",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Scheduled on: $scheduledDate",
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// Details Section
            _buildInfoCard(
              Icons.confirmation_number,
              "Order ID",
              data['order_id'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.calendar_month,
              "Appointment Date",
              scheduledDate,
            ),
            _buildInfoCard(
              Icons.build,
              "Problem Description",
              data['problem'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.two_wheeler,
              "Vehicle Type",
              data['vehicle_type'] ?? 'N/A',
            ),
            _buildInfoCard(
              Icons.access_time,
              "Request Timestamp",
              _formatField(data['timestamp']),
            ),
            _buildInfoCard(
              Icons.schedule,
              "Schedule Timestamp",
              _formatField(data['schedule_timestamp']),
            ),
            _buildInfoCard(
              Icons.calendar_today,
              "Years of Purchase",
              data['years_of_purchase'] ?? 'N/A',
            ),
            _buildInfoCard(Icons.info_outline, "Current Status", displayStatus),
          ],
        ),
      ),
    );
  }
}
