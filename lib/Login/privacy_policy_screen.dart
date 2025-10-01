import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  _PrivacyPolicyScreenState createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTopButton = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        if (_scrollController.offset >= 400) {
          _showBackToTopButton = true;
        } else {
          _showBackToTopButton = false;
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Privacy Policy",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade800],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade50, Colors.deepPurple.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  "Our Commitment to Privacy 🔒",
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Your privacy is important to us. This policy explains what information we collect, how we use it, and your choices regarding your data.",
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 30),
                _buildSectionCard(
                  context,
                  title: "1. Information We Collect 📂",
                  content:
                      "We collect information to provide and improve our services. This may include:",
                  bullets: [
                    "**Personal Information:** Such as your name, vehicle type, model, and contact details, which you provide when booking a service.",
                    "**Location Data:** Your current location to connect you with nearby service providers in case of a breakdown. This is only collected with your consent.",
                    "**Usage Data:** Information on how you interact with the app, such as pages visited and features used, to help us enhance the app's functionality.",
                  ],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  context,
                  title: "2. How We Use Your Information ⚙️",
                  content:
                      "We use the collected data for the following purposes:",
                  bullets: [
                    "**To Provide Services:** To process your service requests, connect you with service providers, and manage your appointments.",
                    "**To Improve Our App:** To analyze user behavior and fix bugs, allowing us to enhance the user experience.",
                    "**For Communication:** To send you updates regarding your service requests and other important notifications.",
                  ],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  context,
                  title: "3. Data Security 🛡️",
                  content:
                      "We are committed to protecting your data. We implement a variety of security measures to maintain the safety of your personal information. However, no method of transmission over the internet is 100% secure.",
                  bullets: [],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  context,
                  title: "4. Third-Party Sharing 🤝",
                  content:
                      "We do not sell, trade, or otherwise transfer your personal information to outside parties without your explicit consent, except to trusted third parties who assist us in operating our app and providing services to you (e.g., service partners).",
                  bullets: [],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  context,
                  title: "5. Your Consent ✅",
                  content:
                      "By using our app, you consent to our privacy policy. If we make any changes to our policy, we will post those changes on this page.",
                  bullets: [],
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton.extended(
              onPressed: _scrollToTop,
              label: const Text("Back to Top"),
              icon: const Icon(Icons.arrow_upward),
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required String content,
    required List<String> bullets,
  }) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white.withOpacity(0.85),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple.shade700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black87),
            ),
            ...bullets
                .map((bullet) => _buildBulletPoint(context, bullet))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 18,
            color: Colors.deepPurple.shade400,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: _parseText(text, context)),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _parseText(String text, BuildContext context) {
    final parts = text.split(RegExp(r'\*\*(.*?)\*\*'));
    final List<TextSpan> spans = [];

    for (int i = 0; i < parts.length; i++) {
      if (i % 2 == 0) {
        spans.add(TextSpan(text: parts[i]));
      } else {
        spans.add(
          TextSpan(
            text: parts[i],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple.shade700,
            ),
          ),
        );
      }
    }
    return spans;
  }
}
