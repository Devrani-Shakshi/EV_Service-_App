import 'package:flutter/material.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:vehicalapp/Shopping.dart';
import 'package:vehicalapp/screens/User/GetAppointment.dart';
import 'package:vehicalapp/screens/User/GetUpdates.dart';
import 'package:vehicalapp/screens/User/SelectService.dart';

class UserApp extends StatefulWidget {
  const UserApp({super.key});

  @override
  State<UserApp> createState() => _UserAppState();
}

class _UserAppState extends State<UserApp> {
  int _bottomNavIndex = 0;

  final iconList = <IconData>[
    Icons.home, // Home
    Icons.shopping_bag, // Orders
    Icons.notifications, // Notifications
    Icons.person, // Profile
  ];

  final List<Widget> _pages = [
    const SelectionService(),
    Getappointment(currentUserId: ''),
    const Getupdates(),
    const Shopping(),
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
