import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

// --- CONFIGURATION AND MAIN APP STARTUP ---

/// NOTE: You must replace this with your actual Firebase options for the app to run.
/// For demonstration purposes, we use a placeholder configuration.
class PlaceholderFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Replace with your actual Firebase.initializeApp() call
    await Firebase.initializeApp(
      options: PlaceholderFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // This often happens in environments where Firebase is not configured,
    // but we allow the app to run for visual testing.
    print(
      "Firebase initialization failed. Ensure you've set up your FirebaseOptions. Error: $e",
    );
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Service Booker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      // AuthStateWrapper handles routing based on login status
      home: const AuthStateWrapper(),
    );
  }
}

// --- AUTHENTICATION STATE HANDLER ---

/// Listens to Firebase Auth state and switches between Login/Selection screens.
class AuthStateWrapper extends StatelessWidget {
  const AuthStateWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If the user is logged in (User object exists)
        if (snapshot.hasData && snapshot.data != null) {
          return const SelectionService();
        }

        // If the user is logged out
        return const LoginScreen();
      },
    );
  }
}

// --- SERVICE SELECTION SCREEN ---

class SelectionService extends StatelessWidget {
  const SelectionService({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the full screen height for the gradient container to cover the whole screen
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Service Booker",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightBlue.shade200,
        actions: [
          // Navigates to a simple dashboard/logout screen
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const UserDashboard()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          // Set height to at least screenHeight to ensure gradient coverage
          constraints: BoxConstraints(minHeight: screenHeight),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.lightBlue.shade50, Colors.lightBlue.shade200],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 40.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Placeholder for Image.asset("assets/logo.png")
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.directions_car,
                    size: 60,
                    color: Color(0xFF4A3298),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Select Your Service",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Quickly book a general service or report an emergency breakdown.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 30),
                const DiscountBanner(),
                const SizedBox(height: 30),

                // General Service Card
                _buildRoleCard(
                  context,
                  title: "General Service",
                  subtitle:
                      "Routine check-up, oil change, maintenance, and pre-booked appointments.",
                  icon: Icons.settings_outlined,
                  color: const Color.fromARGB(255, 220, 112, 148),
                  cardColor: const Color.fromARGB(255, 248, 231, 236),
                  onTap: () {
                    _showGeneralServiceDialog(context);
                  },
                ),
                const SizedBox(height: 20),

                // Breakdown Service Card
                _buildRoleCard(
                  context,
                  title: "Emergency Breakdown",
                  subtitle:
                      "Immediate roadside assistance and urgent repair requests.",
                  icon: Icons.error_outline,
                  color: Colors.orange,
                  cardColor: Colors.orange.shade50,
                  onTap: () {
                    _showBreakdownServiceDialog(context);
                  },
                ),
                const SizedBox(height: 40),
                // Ensures bottom content doesn't get cut off on smaller screens
                SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color cardColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        color: cardColor,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class DiscountBanner extends StatelessWidget {
  const DiscountBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF4A3298),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "A Summer Surprise",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 16),
              ),
              Text(
                "Cashback 20%",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          // Placeholder for Image.asset("assets/logo.png")
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.flash_on, color: Colors.yellow, size: 40),
          ),
        ],
      ),
    );
  }
}

// --- LOGIN/USER DASHBOARD PLACEHOLDERS ---

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login / Sign Up')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Please log in to book a service.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // Placeholder logic: sign in anonymously for testing
                await FirebaseAuth.instance.signInAnonymously();
              },
              child: const Text('Sign In Anonymously (For Demo)'),
            ),
          ],
        ),
      ),
    );
  }
}

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        // Pop the current screen to return to the AuthStateWrapper, which will redirect to LoginScreen
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error logging out: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_circle,
                size: 80,
                color: Colors.blueAccent,
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome Back,',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                user?.email ?? 'Anonymous User',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your User ID (UID): ${user?.uid ?? 'N/A'}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Your booked services will be listed here.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- DIALOG FUNCTIONS (UPDATED WITH USER ID) ---

Future<void> _showGeneralServiceDialog(BuildContext context) async {
  final _formKey = GlobalKey<FormState>();
  final vehicleTypeController = TextEditingController();
  final modelNameController = TextEditingController();
  final yearsOfPurchaseController = TextEditingController();
  final problemController = TextEditingController();
  final appointmentDateController = TextEditingController();

  // 1. Get the current user's ID
  final userId = FirebaseAuth.instance.currentUser?.uid;

  if (userId == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You must be logged in to book a service."),
        ),
      );
    }
    return;
  }

  await showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Book a General Service",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: vehicleTypeController,
                  decoration: _inputDecoration('Vehicle Type'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter vehicle type'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: modelNameController,
                  decoration: _inputDecoration('Model Name'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter model name'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: yearsOfPurchaseController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Years of Purchase'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter years of purchase'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: problemController,
                  decoration: _inputDecoration('Describe the problem'),
                  maxLines: 3,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please describe the problem'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: appointmentDateController,
                  readOnly: true,
                  decoration: _inputDecoration(
                    'Expected Appointment Date',
                    suffixIcon: Icons.calendar_today,
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (pickedDate != null) {
                      appointmentDateController.text = DateFormat(
                        'dd-MM-yyyy',
                      ).format(pickedDate);
                    }
                  },
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please select a date'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final db = FirebaseFirestore.instance;
                final docRef = await db.collection("Service").add({
                  // 2. Save the current user's ID
                  "user_id": userId,
                  "service_type": "General",
                  "membership": "No",
                  "vehicle_type": vehicleTypeController.text,
                  "model_name": modelNameController.text,
                  "years_of_purchase": yearsOfPurchaseController.text,
                  "problem": problemController.text,
                  "appointment_date": appointmentDateController.text,
                  "status": "pending",
                  "timestamp": FieldValue.serverTimestamp(),
                });

                // Update the document to include its own ID as the order_id
                await docRef.update({"order_id": docRef.id});

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Appointment booked! You will be updated soon.",
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
            child: const Text('Get Appointment'),
          ),
        ],
      );
    },
  );
}

Future<void> _showBreakdownServiceDialog(BuildContext context) async {
  final _formKey = GlobalKey<FormState>();
  final vehicleTypeController = TextEditingController();
  final companyController = TextEditingController();
  final modelNameController = TextEditingController();
  final yearsOfPurchaseController = TextEditingController();
  final problemController = TextEditingController();
  final locationController = TextEditingController();

  // 1. Get the current user's ID
  final userId = FirebaseAuth.instance.currentUser?.uid;

  if (userId == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You must be logged in to report a breakdown."),
        ),
      );
    }
    return;
  }

  await showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Report a Breakdown",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: vehicleTypeController,
                  decoration: _inputDecoration(
                    'Vehicle Type',
                    hintText: 'e.g., Car, Bike, Truck',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter vehicle type'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: companyController,
                  decoration: _inputDecoration(
                    'Vehicle Company',
                    hintText: 'e.g., Maruti, Honda',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter vehicle company'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: modelNameController,
                  decoration: _inputDecoration('Vehicle Model'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter vehicle model'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: yearsOfPurchaseController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Year of Purchase'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter year of purchase'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: problemController,
                  decoration: _inputDecoration('Describe the problem'),
                  maxLines: 3,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please describe the problem'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: locationController,
                  decoration: _inputDecoration(
                    'Your Current Location',
                    hintText: 'e.g., Street name, city',
                    suffixIcon: Icons.location_on,
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter your location'
                      : null,
                  onTap: () {
                    // In a real app, this would open a map or use Geolocation APIs
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Location input simulation. Please type your location.",
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final db = FirebaseFirestore.instance;
                final docRef = await db.collection("Service").add({
                  // 2. Save the current user's ID
                  "user_id": userId,
                  "service_type": "Breakdown",
                  "location": locationController.text,
                  "problem": problemController.text,
                  "model_name": modelNameController.text,
                  "company": companyController.text,
                  "vehicle_type": vehicleTypeController.text,
                  "years_of_purchase": yearsOfPurchaseController.text,
                  "membership": "No",
                  "status": "pending",
                  "timestamp": FieldValue.serverTimestamp(),
                });

                // Update the document to include its own ID as the order_id
                await docRef.update({"order_id": docRef.id});

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Breakdown report submitted! Help is on the way.",
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
            child: const Text('Send Help'),
          ),
        ],
      );
    },
  );
}

// Helper function for consistent input decoration
InputDecoration _inputDecoration(
  String label, {
  String? hintText,
  IconData? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hintText,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.blueAccent),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.blue, width: 2),
    ),
    suffixIcon: suffixIcon != null
        ? Icon(suffixIcon, color: Colors.blueGrey)
        : null,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );
}
