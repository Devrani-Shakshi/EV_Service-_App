import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Getupdates extends StatelessWidget {
  const Getupdates({super.key});

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Get Updtaes'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: const Center(child: Text('Welcome, user!')),
    );
  }
}
