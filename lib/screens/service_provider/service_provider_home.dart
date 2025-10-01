import 'package:flutter/material.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:vehicalapp/screens/service_provider/Appointment.dart';
import 'package:vehicalapp/screens/service_provider/ManageRequest.dart';
import 'package:vehicalapp/screens/service_provider/RequestList.dart';
import 'package:vehicalapp/Shopping.dart';

class ServiceProviderApp extends StatefulWidget {
  const ServiceProviderApp({super.key});

  @override
  State<ServiceProviderApp> createState() => _ServiceProviderAppState();
}

class _ServiceProviderAppState extends State<ServiceProviderApp> {
  int _bottomNavIndex = 0;

  final iconList = <IconData>[
    Icons.dashboard, // Dashboard
    Icons.list_alt, // Orders / Jobs
    Icons.people, // Mechanics / Team
    Icons.person, // Profile
  ];

  final List<Widget> _pages = [
    const RequestList(),
    Shopping(),
    const AppointmentRequest(),
    const Managerequest(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: _pages[_bottomNavIndex],

        bottomNavigationBar: AnimatedBottomNavigationBar(
          icons: iconList,
          activeIndex: _bottomNavIndex,
          gapLocation: GapLocation.none,
          notchSmoothness: NotchSmoothness.defaultEdge,
          leftCornerRadius: 32,
          rightCornerRadius: 32,
          activeColor: Colors.blue,
          inactiveColor: Colors.grey,
          backgroundColor: Colors.white,
          onTap: (index) => setState(() => _bottomNavIndex = index),
        ),
      ),
    );
  }
}
