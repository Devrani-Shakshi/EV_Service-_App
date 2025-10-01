import 'package:flutter/material.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:vehicalapp/screens/shopkeeper/ManageOrder.dart';
import 'package:vehicalapp/screens/shopkeeper/OrderList.dart';
import 'package:vehicalapp/screens/shopkeeper/ProductList.dart';
import 'package:vehicalapp/screens/shopkeeper/AddProduct.dart';

class ShopkeeperApp extends StatefulWidget {
  const ShopkeeperApp({super.key});

  @override
  State<ShopkeeperApp> createState() => _ShopkeeperAppState();
}

class _ShopkeeperAppState extends State<ShopkeeperApp> {
  int _bottomNavIndex = 0;

  final iconList = <IconData>[
    Icons.home,
    Icons.add_shopping_cart,
    Icons.list_alt,
    Icons.shopping_bag_rounded,
  ];

  final List<Widget> _pages = [
    ProductListPage(),
    AddProductScreen(),
    Manageorder(),
    Orderlist(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    );
  }
}
