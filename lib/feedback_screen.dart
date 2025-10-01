// Import necessary packages
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  double _rating = 4;
  bool _isSubmitting = false;

  late final AnimationController _animController;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
    _fetchUserData();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      _emailCtrl.text = user.email ?? '';

      try {
        final customerDoc = await FirebaseFirestore.instance
            .collection('customers')
            .doc(user.uid)
            .get(const GetOptions(source: Source.serverAndCache));

        if (customerDoc.exists) {
          final customerData = customerDoc.data() as Map<String, dynamic>;
          final fetchedName = customerData['name'] as String?;

          if (fetchedName != null && fetchedName.isNotEmpty) {
            _nameCtrl.text = fetchedName;
          } else {
            _nameCtrl.text = user.displayName ?? 'User';
          }
        } else {
          _nameCtrl.text = user.displayName ?? 'User';
        }
      } catch (e) {
        debugPrint("Error fetching user data for Feedback: $e");
        _nameCtrl.text = user.displayName ?? 'User';
      }
    } else {
      _nameCtrl.text = 'Guest';
      _emailCtrl.text = '';
    }
  }

  // ------------------------------------------------------------------
  // ✅ MODIFIED: _submit function to show AlertDialog and pop on OK.
  // ------------------------------------------------------------------
  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      if (!mounted) return;

      setState(() {
        _isSubmitting = true;
      });

      final feedbackData = {
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'rating': _rating,
        'message': _messageCtrl.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
        'userId': FirebaseAuth.instance.currentUser?.uid,
      };

      try {
        await FirebaseFirestore.instance
            .collection('feedback')
            .add(feedbackData);

        if (mounted) {
          // Reset form fields
          _emailCtrl.clear();
          _messageCtrl.clear();

          setState(() {
            _rating = 4;
            _isSubmitting = false;
          });
          _fetchUserData();

          // Show Success Dialog
          await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 28),
                  SizedBox(width: 10),
                  Text('Feedback Submitted!'),
                ],
              ),
              content: Text('Thank you!!! Your feedback is important to us.'),
              actions: [
                TextButton(
                  onPressed: () {
                    // 1. Pop the dialog
                    Navigator.of(ctx).pop();
                    // 2. Pop the FeedbackScreen
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to submit feedback: $e'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    }
  }
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFFB3E5FC),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeIn,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeaderCard(
                  rating: _rating,
                  onChanged: (v) => setState(() => _rating = v),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildTextFormField(
                            controller: _emailCtrl,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => (v == null || !v.contains('@'))
                                ? 'Enter a valid email'
                                : null,
                            readOnly: true,
                          ),
                          const SizedBox(height: 16),
                          _buildTextFormField(
                            controller: _messageCtrl,
                            label: 'Your feedback',
                            icon: Icons.feedback_outlined,
                            maxLines: 5,
                            validator: (v) =>
                                (v == null || v.trim().length < 10)
                                ? 'Please write at least 10 characters'
                                : null,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded),
                              label: Text(
                                _isSubmitting
                                    ? 'Submitting...'
                                    : 'Submit Feedback',
                              ),
                              onPressed: _isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLines = 1,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: readOnly ? Colors.grey[100] : Colors.grey[50],
      ),
      validator: validator,
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onChanged;
  const _HeaderCard({required this.rating, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_emotions_outlined,
                  color: Colors.amber,
                  size: 30,
                ),
                const SizedBox(width: 12),
                Text(
                  'Rate your experience',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final isFilled = i < rating.round();
                return GestureDetector(
                  onTap: () => onChanged((i + 1).toDouble()),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    scale: isFilled ? 1.2 : 1.0,
                    child: Icon(
                      isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                      color: Colors.amber,
                      size: 40,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
