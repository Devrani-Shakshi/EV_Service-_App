import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String email;
  final String name;
  final String mobile;

  const ChangePasswordScreen({
    super.key,
    required this.email,
    required this.name,
    required this.mobile, // Corrected: removed duplicate 'required' keyword
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  bool _obscureCurrentPassword = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Password is required";
    if (value.length < 8) return "Password must be at least 8 characters";
    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value))
      return "Must contain at least 1 uppercase letter";
    if (!RegExp(r'(?=.*[a-z])').hasMatch(value))
      return "Must contain at least 1 lowercase letter";
    if (!RegExp(r'(?=.*\d)').hasMatch(value))
      return "Must contain at least 1 number";
    if (!RegExp(r'(?=.*[@$!%*?&])').hasMatch(value))
      return "Must contain at least 1 special character";
    return null;
  }

  /// Attempts to re-authenticate the user with their current password.
  Future<bool> _reauthenticateUser(User user, String password) async {
    // Sanity check to ensure the user has an email, which is required for EmailAuthProvider
    if (user.email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cannot re-authenticate: User email is missing."),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Check: Ensure user is linked to the email/password provider
    final bool isPasswordProviderLinked = user.providerData.any(
      (info) => info.providerId == EmailAuthProvider.PROVIDER_ID,
    );

    if (!isPasswordProviderLinked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Cannot change password. Your account was created using a social login (Google, Facebook, etc.).",
          ),
          backgroundColor: Colors.orange,
        ),
      );
      debugPrint(
        'Error: User is not linked to Email/Password provider. The current provider is likely social.',
      );
      return false;
    }

    try {
      // Log the email being used for debugging purposes
      debugPrint('Attempting re-authentication for email: ${user.email}');

      // 1. Create a credential using the user's current email and the entered password.
      final AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      // 2. Re-authenticate the user using the credential.
      await user.reauthenticateWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      String message = "Failed to verify current password.";

      // Handle common re-authentication errors
      if (e.code == 'wrong-password' || e.code == 'user-not-found') {
        // This is the most common error: the current password is wrong.
        message = "Incorrect current password. Please try again.";
      } else if (e.code == 'requires-recent-login') {
        // This happens if the user signed in too long ago.
        message =
            "Security check failed. Please log out and log back in to change your password.";
      }

      // Show error message on the screen
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
      return false;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "An unexpected error occurred during re-authentication.",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    if (passwordController.text.trim() != confirmController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("New passwords do not match"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final String newPassword = passwordController.text.trim();
    final String currentPassword = currentPasswordController.text.trim();
    final User? user = _auth.currentUser;

    if (user == null || user.email != widget.email) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error: User session invalid. Please log in."),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      // 1. Re-authenticate the user first (required for updatePassword)
      final bool reauthenticated = await _reauthenticateUser(
        user,
        currentPassword,
      );

      // If re-authentication fails, stop here. Error message already shown.
      if (!reauthenticated) {
        return;
      }

      // 2. Update password in Firebase Authentication
      await user.updatePassword(newPassword);

      // 3. Update the 'password' field in Firestore (find document by email)
      final customersCollection = FirebaseFirestore.instance.collection(
        'customers',
      );

      // Query the 'customers' collection where the 'email' field matches the current user's email
      final querySnapshot = await customersCollection
          .where('email', isEqualTo: widget.email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // If the document is found, update the 'password' field using its actual document ID
        final docId = querySnapshot.docs.first.id;
        await customersCollection.doc(docId).update({'password': newPassword});
      } else {
        // Optional: Log a warning if the Firestore doc wasn't found
        debugPrint(
          "Warning: Firestore customer document not found for email: ${widget.email}. Only Firebase Auth password was updated.",
        );
      }

      // Show Success Dialog and navigate
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Success!",
            style: TextStyle(
              color: Colors.deepPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            "Your password has been updated successfully. You will now be signed out.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Sign out the user and navigate to login screen
                _auth.signOut();
                // Assuming you have a named route '/login'
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    } on FirebaseAuthException catch (e) {
      // Catching errors specifically from updatePassword (e.g., weak password)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Password Update Error: ${e.message}"),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFD1C4E9),
                Color(0xFFB39DDB),
                Color(0xFF9575CD),
                Color(0xFF7E57C2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Hello, ${widget.name}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Enter your current and new password below",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Current Password Field
                      TextFormField(
                        controller: currentPasswordController,
                        obscureText: _obscureCurrentPassword,
                        validator: (value) => value == null || value.isEmpty
                            ? "Current password is required"
                            : null,
                        decoration: InputDecoration(
                          labelText: "Current Password",
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: Colors.deepPurple,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureCurrentPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.deepPurple,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureCurrentPassword =
                                    !_obscureCurrentPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // New Password Field
                      TextFormField(
                        controller: passwordController,
                        obscureText: _obscurePassword,
                        validator: _validatePassword,
                        decoration: InputDecoration(
                          labelText: "New Password",
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.deepPurple,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.deepPurple,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Confirm Password Field
                      TextFormField(
                        controller: confirmController,
                        obscureText: _obscureConfirm,
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return "Confirm password is required";
                          if (value != passwordController.text.trim())
                            return "Passwords do not match";
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "Confirm New Password",
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.deepPurple,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.deepPurple,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirm = !_obscureConfirm;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _changePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "Update Password",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
