import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // State for managing the edit mode
  bool _isEditing = false;
  bool _isSaving = false;

  // Controllers for text fields
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  // The Document ID is the customer's UID, which is used for updates
  String? _documentId;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  // Function to handle saving the updated profile data
  Future<void> _updateProfile() async {
    // We don't validate email because we assume it's read-only/managed by Auth
    if (!_formKey.currentState!.validate() || _documentId == null) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Update the document using the known Document ID (which is the Auth UID)
      await FirebaseFirestore.instance
          .collection('customers')
          .doc(_documentId)
          .update({
            'name': _nameController.text.trim(),
            // 'email': _emailController.text.trim(), // Best to update email via Firebase Auth
            'mobile': _mobileController.text.trim(),
          });

      if (mounted) {
        setState(() {
          _isEditing = false;
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: ${e.message}')),
        );
      }
    }
  }

  // Helper function to build a profile detail row/field
  Widget _buildProfileDetail({
    required IconData icon,
    required String label,
    required String value,
    TextEditingController? controller,
    bool isEditable = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    if (isEditable) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          // Only validate Name and Mobile, Email is often restricted
          validator: (val) {
            if (val!.isEmpty) return '$label cannot be empty';
            if (keyboardType == TextInputType.phone && val.length < 10)
              return 'Invalid mobile number';
            return null;
          },
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: Colors.blue),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
      );
    }
    // Read-only view
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Listen to the FirebaseAuth state
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text("Profile")),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final User? currentUser = authSnapshot.data;

        if (currentUser == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil('/login', (route) => false);
          });
          return const Scaffold(
            body: Center(child: Text("Redirecting to login...")),
          );
        }

        final String customerUid = currentUser.uid;

        // 2. OPTIMIZED FETCH: Get the single document directly by its ID
        final Stream<DocumentSnapshot> profileDocumentStream = FirebaseFirestore
            .instance
            .collection("customers")
            .doc(customerUid) // Directly fetching by Document ID (the Auth UID)
            .snapshots();

        return Scaffold(
          appBar: AppBar(
            title: Text(_isEditing ? "Edit Profile" : "Profile"),
            backgroundColor: const Color(0xFF81D4FA),
            elevation: 0,
            actions: [
              if (_isSaving)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Floating Action Button for toggling Edit/Save
          floatingActionButton: FloatingActionButton(
            backgroundColor: _isEditing ? Colors.green : Colors.blue,
            onPressed: _isSaving
                ? null // Disable button while saving
                : () {
                    if (_isEditing) {
                      _updateProfile(); // Save when currently editing
                    } else {
                      setState(() {
                        _isEditing = true; // Enter edit mode
                      });
                    }
                  },
            child: Icon(
              _isEditing ? Icons.save : Icons.edit,
              color: Colors.white,
            ),
          ),
          // 3. Changed StreamBuilder to listen for a single DocumentSnapshot
          body: StreamBuilder<DocumentSnapshot>(
            stream: profileDocumentStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              // Check if the document exists
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      "Customer profile data not found. Please ensure the Firestore Document ID for this user matches the Auth UID.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                );
              }

              final DocumentSnapshot profileDoc = snapshot.data!;
              final data = profileDoc.data() as Map<String, dynamic>;

              // 4. Initialize controllers and document ID on first load/change
              if (_documentId == null || _documentId != profileDoc.id) {
                _documentId = profileDoc.id;
                _nameController.text = data["name"] ?? "";
                _mobileController.text = data["mobile"] ?? "";
                // Note: We don't set the email controller if we want it to be read-only
              }

              // Extract Data for display
              final currentName = data["name"] ?? "User Name Missing";
              final currentEmail =
                  data["email"] ?? currentUser.email ?? "Email Missing";
              final currentMobile = data["mobile"] ?? "Mobile Missing";
              final role = data["role"] ?? "Role Missing";

              return Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Card(
                    color: Colors.white,
                    elevation: 8,
                    margin: const EdgeInsets.all(20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(30),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.blue,
                              child: Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Name Field (Editable or View)
                            _buildProfileDetail(
                              icon: Icons.person,
                              label: "Full Name",
                              value: currentName,
                              controller: _nameController,
                              isEditable: _isEditing,
                            ),

                            // Email Field (Read-Only)
                            _buildProfileDetail(
                              icon: Icons.email,
                              label: "Email",
                              value: currentEmail,
                              isEditable: false,
                            ),

                            // Mobile Field (Editable or View)
                            _buildProfileDetail(
                              icon: Icons.phone,
                              label: "Mobile Number",
                              value: currentMobile,
                              controller: _mobileController,
                              isEditable: _isEditing,
                              keyboardType: TextInputType.phone,
                            ),

                            // Role Field (Read-Only)
                            _buildProfileDetail(
                              icon: Icons.badge,
                              label: "Role",
                              value: role,
                              isEditable: false,
                            ),

                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () async {
                                  await FirebaseAuth.instance.signOut();
                                  if (mounted) {
                                    Navigator.of(
                                      context,
                                    ).pushNamedAndRemoveUntil(
                                      '/login',
                                      (route) => false,
                                    );
                                  }
                                },
                                child: const Text("Logout"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
