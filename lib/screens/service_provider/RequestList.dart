import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import for session data
import 'package:vehicalapp/screens/service_provider/AppointmentList.dart';
import 'package:vehicalapp/screens/service_provider/rejectedRequests.dart';
// Assuming these screens exist in your project structure
import '../../profile_screen.dart';
import '../../feedback_screen.dart';
import '../../about_app_screen.dart';
import '../../Login/privacy_policy_screen.dart';

// --- NEW WIDGET TO FETCH USER DATA AND DISPLAY THE DRAWER ---
class UserAwareDrawer extends StatelessWidget {
  const UserAwareDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      // Return a basic drawer for logged-out users
      return const AppDrawer(
        name: 'Guest User',
        email: 'Please log in',
        role: 'Guest',
      );
    }

    // StreamBuilder to fetch user's profile data from Firestore
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("customers") // Collection name from your previous context
          .doc(currentUser.uid)
          .snapshots(),
      builder: (context, snapshot) {
        String name = 'Loading...';
        String email = currentUser.email ?? 'Loading...';
        String role = 'Loading...';

        if (snapshot.hasError) {
          name = 'Error';
          email = 'Failed to load profile';
        }

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          name = data["name"] ?? currentUser.displayName ?? 'User';
          email = data["email"] ?? currentUser.email ?? 'Email Not Found';
          // Assuming 'role' is stored in the user document
          role = data["role"] ?? 'Customer';
        }

        // Pass the fetched or default data to the actual AppDrawer UI
        return AppDrawer(name: name, email: email, role: role);
      },
    );
  }
}
// --- END NEW WIDGET ---

class RequestList extends StatelessWidget {
  const RequestList({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Service Requests",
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
      // Use the new UserAwareDrawer here
      drawer: const UserAwareDrawer(),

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
              .collection('Service')
              .where('status', isEqualTo: 'pending')
              .snapshots(),
          builder: (context, serviceSnapshot) {
            if (serviceSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blueAccent),
              );
            }
            if (serviceSnapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${serviceSnapshot.error}',
                  style: GoogleFonts.poppins(color: Colors.redAccent),
                ),
              );
            }
            final serviceDocs = serviceSnapshot.data?.docs ?? [];
            if (serviceDocs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.request_page,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No pending service requests.",
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              itemCount: serviceDocs.length,
              itemBuilder: (context, index) {
                final serviceDoc = serviceDocs[index];
                final serviceData = serviceDoc.data() as Map<String, dynamic>;

                final serviceType = serviceData['service_type'] ?? 'N/A';
                final problem = serviceData['problem'] ?? 'N/A';
                final vehicleType = serviceData['vehicle_type'] ?? 'N/A';
                final location = serviceData['location'] ?? 'N/A';
                final userName = serviceData['userName'] ?? 'User';

                return InkWell(
                  onTap: () {
                    _showRequestDetailsDialog(context, serviceDoc);
                  },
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
                          _getIconForServiceType(serviceType),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Request from $userName',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Service Type: $serviceType',
                                  style: GoogleFonts.poppins(
                                    color: Colors.black54,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildDetailRow(
                                  'Problem:',
                                  problem,
                                  Icons.build_outlined,
                                ),
                                _buildDetailRow(
                                  'Vehicle:',
                                  vehicleType,
                                  Icons.directions_car_filled_outlined,
                                ),
                                if (location != 'N/A')
                                  _buildDetailRow(
                                    'Location:',
                                    location,
                                    Icons.location_on_outlined,
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey,
                            size: 20,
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

  Widget _getIconForServiceType(String type) {
    IconData iconData;
    Color iconColor;
    switch (type.toLowerCase()) {
      case 'breakdown':
        iconData = Icons.local_shipping;
        iconColor = Colors.red.shade800;
        break;
      case 'general':
      default:
        iconData = Icons.build_circle;
        iconColor = Colors.green.shade800;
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

  void _showRequestDetailsDialog(BuildContext context, DocumentSnapshot doc) {
    final serviceData = doc.data() as Map<String, dynamic>;
    final serviceType = serviceData['service_type'] ?? 'N/A';
    final isBreakdown = serviceType.toLowerCase() == 'breakdown';

    if (isBreakdown) {
      _showBreakdownDetailsDialog(context, doc, serviceData);
    } else {
      _showGeneralServiceDialog(context, doc, serviceData);
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  void _showGeneralServiceDialog(
    BuildContext context,
    DocumentSnapshot doc,
    Map<String, dynamic> serviceData,
  ) {
    final appointmentDateController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Assign Appointment Date",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow('User:', serviceData['userName'] ?? 'N/A'),
                _buildInfoRow(
                  'Vehicle Type:',
                  serviceData['vehicle_type'] ?? 'N/A',
                ),
                _buildInfoRow('Model:', serviceData['model_name'] ?? 'N/A'),
                _buildInfoRow(
                  'Expected Date:',
                  serviceData['appointment_date'] ?? 'N/A',
                ),
                _buildInfoRow('Problem:', serviceData['problem'] ?? 'N/A'),
                _buildInfoRow(
                  'Purchase Year:',
                  serviceData['years_of_purchase'] ?? 'N/A',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: appointmentDateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Select Appointment Date',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (pickedDate != null) {
                      final formattedDate = DateFormat(
                        'dd-MM-yyyy',
                      ).format(pickedDate);
                      appointmentDateController.text = formattedDate;
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (appointmentDateController.text.isNotEmpty) {
                  _assignAppointment(
                    context,
                    doc,
                    appointmentDateController.text,
                  );
                  Navigator.of(dialogContext).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select an appointment date.'),
                    ),
                  );
                }
              },
              child: const Text('Assign Date'),
            ),
          ],
        );
      },
    );
  }

  void _showBreakdownDetailsDialog(
    BuildContext context,
    DocumentSnapshot doc,
    Map<String, dynamic> serviceData,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Breakdown Service Details",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow('User:', serviceData['userName'] ?? 'N/A'),
                _buildInfoRow(
                  'Vehicle Type:',
                  serviceData['vehicle_type'] ?? 'N/A',
                ),
                if (serviceData.containsKey('company'))
                  _buildInfoRow('Company:', serviceData['company'] ?? 'N/A'),
                _buildInfoRow('Model:', serviceData['model_name'] ?? 'N/A'),
                _buildInfoRow('Problem:', serviceData['problem'] ?? 'N/A'),
                _buildInfoRow(
                  'Purchase Year:',
                  serviceData['years_of_purchase'] ?? 'N/A',
                ),
                _buildInfoRow('Location:', serviceData['location'] ?? 'N/A'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                _handleRejectRequest(context, doc);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Reject', style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () {
                _handleAcceptRequest(context, doc);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Accept'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleAcceptRequest(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {
    final db = FirebaseFirestore.instance;
    final data = doc.data() as Map<String, dynamic>;
    final originalDocId = doc.id;

    try {
      await db.collection('acceptedRequests').add({
        ...data,
        'status': 'accepted',
        'acceptedTimestamp': FieldValue.serverTimestamp(),
      });

      await db.collection('Service').doc(originalDocId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request accepted and moved to accepted requests.'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to accept request: $e')));
    }
  }

  Future<void> _handleRejectRequest(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {
    final db = FirebaseFirestore.instance;
    final data = doc.data() as Map<String, dynamic>;
    final originalDocId = doc.id;

    try {
      await db.collection('rejectedRequests').add({
        ...data,
        'status': 'rejected',
        'rejectedTimestamp': FieldValue.serverTimestamp(),
      });

      await db.collection('Service').doc(originalDocId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request rejected and moved to rejected requests.'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to reject request: $e')));
    }
  }

  Future<void> _assignAppointment(
    BuildContext context,
    DocumentSnapshot doc,
    String appointmentDate,
  ) async {
    final db = FirebaseFirestore.instance;
    final data = doc.data() as Map<String, dynamic>;
    final originalDocId = doc.id;

    try {
      await db.collection('appointments').add({
        ...data,
        'status': 'scheduled',
        'appointment_date_assigned': appointmentDate,
        'schedule_timestamp': FieldValue.serverTimestamp(),
      });

      await db.collection('Service').doc(originalDocId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment scheduled and moved to appointments.'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to schedule appointment: $e')),
      );
    }
  }
}

// The AppDrawer now takes user details as required parameters
class AppDrawer extends StatelessWidget {
  final String name;
  final String email;
  final String role; // e.g., Customer, Shopkeeper, Service Provider, Mechanic

  const AppDrawer({
    super.key,
    required this.name,
    required this.email,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    // Determine initials for the avatar
    final String initials = (name.isNotEmpty)
        ? name
              .trim()
              .split(' ')
              .map((e) => e.isNotEmpty ? e[0] : '')
              .take(2)
              .join()
              .toUpperCase()
        : role.isNotEmpty
        ? role[0].toUpperCase()
        : 'U';

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  initials,
                  style: const TextStyle(fontSize: 22, color: Colors.blue),
                ),
              ),
              accountName: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              accountEmail: Text(
                email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              otherAccountsPictures: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    role,
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            _DrawerTile(
              icon: Icons.person_outline,
              title: 'Profile',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.feedback_outlined,
              title: 'Feedback',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FeedbackScreen()),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.info_outline,
              title: 'About Application',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutAppScreen()),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.person_outline,
              title: 'Rejected Requests',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RejectedRequestsScreen(),
                    ),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.person_outline,
              title: 'Appointments',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AppointmentList()),
                  );
                });
              },
            ),
            const Spacer(),
            const Divider(height: 0),
            _DrawerTile(
              icon: Icons.logout,
              title: 'Logout',
              iconColor: Colors.red,
              onTap: () async {
                // Ensure the context is still mounted before using it after an await
                if (context.mounted) {
                  Navigator.pop(context);
                  await FirebaseAuth.instance.signOut();
                  // Navigate to login screen and remove all previous routes
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (route) => false,
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Updated DrawerTile with better visual feedback
class _DrawerTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
  });

  @override
  State<_DrawerTile> createState() => _DrawerTileState();
}

class _DrawerTileState extends State<_DrawerTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: _hover ? Colors.blue.withOpacity(0.06) : Colors.transparent,
        child: ListTile(
          leading: Icon(
            widget.icon,
            color:
                widget.iconColor ?? (_hover ? Colors.blue : Colors.grey[600]),
          ),
          title: Text(
            widget.title,
            style: GoogleFonts.poppins(
              fontWeight: _hover ? FontWeight.w600 : FontWeight.w500,
              color: _hover ? Colors.blue : Colors.black87,
            ),
          ),
          trailing: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _hover ? 1 : 0,
            child: const Icon(Icons.chevron_right, color: Colors.blue),
          ),
          onTap: widget.onTap,
        ),
      ),
    );
  }
}
