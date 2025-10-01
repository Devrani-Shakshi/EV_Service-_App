import 'package:flutter/material.dart';

class Servicepage extends StatelessWidget {
  const Servicepage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("User Home")),
      body: const Center(
        child: Text(
          "👋 Welcome to your  service page !",
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}
