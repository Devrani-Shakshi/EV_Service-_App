import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Assuming these imports are correct based on your project structure
import 'package:vehicalapp/Login/privacy_policy_screen.dart';
import 'package:vehicalapp/about_app_screen.dart';
import 'package:vehicalapp/feedback_screen.dart';
import 'package:vehicalapp/profile_screen.dart';
import 'package:vehicalapp/screens/shopkeeper/ProductEditPage.dart';

// ====================================================================
// PRODUCT LIST PAGE
// ====================================================================

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<DocumentSnapshot> _allProductDocs = [];
  List<DocumentSnapshot> _filteredProductDocs = [];

  // Initialize with fallback/guest data
  String _userName = 'Guest User';
  String _userEmail = 'guest@vehicalapp.com';
  String _userRole = 'Guest';

  // --- NEW: Current User UID ---
  final String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;
  // -----------------------------

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterProducts);
    // Fetch user data when the page initializes
    _fetchUserData();
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterProducts);
    _searchController.dispose();
    super.dispose();
  }

  /// Fetches the current user's details from the 'customers' collection
  void _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final userId = user.uid; // The Firebase Auth UID

      try {
        // --- CORRECTED FIX: Using a query to match the 'customerID' field ---
        final querySnapshot = await FirebaseFirestore.instance
            .collection('customers')
            .where('customerID', isEqualTo: userId)
            .limit(1)
            .get();

        // Update state if the document exists
        if (querySnapshot.docs.isNotEmpty) {
          final customerDoc = querySnapshot.docs.first;
          final customerData = customerDoc.data();

          setState(() {
            _userName =
                customerData['name'] ?? user.email?.split('@').first ?? 'User';
            _userEmail = customerData['email'] ?? user.email ?? 'No Email';
            _userRole = customerData['role'] ?? 'Customer';
          });
        }
        // -------------------------------------------------------------------
        else {
          // Fallback to basic info from FirebaseAuth if document is missing
          setState(() {
            _userEmail = user.email ?? 'No Email';
            _userName = user.email?.split('@').first ?? 'User';
            _userRole = 'User';
          });
        }
      } catch (e) {
        debugPrint("Error fetching user data from Firestore: $e");
        // Final fallback
        setState(() {
          _userEmail = user.email ?? 'No Email';
          _userName = user.email?.split('@').first ?? 'User';
        });
      }
    }
  }

  void _filterProducts() {
    // This method filters the already fetched _allProductDocs
    // which are now guaranteed to be only the current user's products.
    final query = _searchController.text.toLowerCase();

    // We update the filtered list only when the search query changes
    if (_allProductDocs.isEmpty && query.isEmpty) return;

    setState(() {
      if (query.isEmpty) {
        _filteredProductDocs = _allProductDocs;
      } else {
        _filteredProductDocs = _allProductDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data == null) return false;

          final productName = data['productName']?.toLowerCase() ?? '';
          final category = data['category']?.toLowerCase() ?? '';
          final company = data['company']?.toLowerCase() ?? '';

          return productName.contains(query) ||
              category.contains(query) ||
              company.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Safety check: if user is logged out, show an error or redirect.
    if (_currentUserId == null) {
      return const Scaffold(
        body: Center(child: Text("Error: User not logged in.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Products",
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blueAccent),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search your products...",
                prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
              ),
            ),
          ),
        ),
      ),
      // Pass fetched user data to the drawer (must NOT use const here)
      drawer: AppDrawer(name: _userName, email: _userEmail, role: _userRole),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlue.shade50, Colors.lightBlue.shade200],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        // --- MODIFIED: Stream only documents matching the current user's UID ---
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('products')
              .where(
                'shopkeeperUID',
                isEqualTo: _currentUserId,
              ) // <- KEY CHANGE
              .snapshots(),
          builder: (context, productSnapshot) {
            if (productSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blueAccent),
              );
            }
            if (productSnapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${productSnapshot.error}',
                  style: GoogleFonts.poppins(color: Colors.redAccent),
                ),
              );
            }

            // 1. Get all documents from the stream (which are now only the user's products)
            _allProductDocs = productSnapshot.data?.docs ?? [];

            // 2. Apply local filtering based on search query
            final query = _searchController.text.toLowerCase();
            _filteredProductDocs = _allProductDocs.where((doc) {
              final data = doc.data() as Map<String, dynamic>?;
              if (data == null) return false;

              final productName = data['productName']?.toLowerCase() ?? '';
              final category = data['category']?.toLowerCase() ?? '';
              final company = data['company']?.toLowerCase() ?? '';

              return productName.contains(query) ||
                  category.contains(query) ||
                  company.contains(query);
            }).toList();

            if (_filteredProductDocs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _searchController.text.isEmpty
                          ? "You haven't added any products yet."
                          : "No products matched your search.",
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              itemCount: _filteredProductDocs.length,
              itemBuilder: (context, index) {
                final productDoc = _filteredProductDocs[index];
                final productData = productDoc.data() as Map<String, dynamic>?;

                // Safety check for null data
                if (productData == null) return const SizedBox.shrink();

                final modelName = productData['model'] ?? 'N/A';
                final productName = productData['productName'] ?? 'N/A';
                final price = productData['price']?.toString() ?? 'N/A';
                final category = productData['category'] ?? 'N/A';
                final vehicleType = productData['vehicleType'] ?? 'N/A';
                final company = productData['company'] ?? 'N/A';

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductEditPage(
                          productDocId: productDoc.id,
                          productData: productData,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          _getIconForVehicleType(vehicleType),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  productName,
                                  style: GoogleFonts.poppins(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'by $company',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildDetailRow(
                                  'Price:',
                                  '₹$price',
                                  Icons.monetization_on_outlined,
                                ),
                                _buildDetailRow(
                                  'Category:',
                                  category,
                                  Icons.category_outlined,
                                ),
                                _buildDetailRow(
                                  'Model:',
                                  modelName,
                                  Icons.model_training_outlined,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Helper methods for UI elements (unchanged)
  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label ',
            style: GoogleFonts.poppins(
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getIconForVehicleType(String type) {
    IconData iconData;
    Color iconColor;
    switch (type.toLowerCase()) {
      case 'car':
        iconData = Icons.directions_car_filled;
        iconColor = Colors.blue.shade800;
        break;
      case 'motorcycle':
      case 'bike':
        iconData = Icons.two_wheeler;
        iconColor = Colors.green.shade800;
        break;
      case 'truck':
        iconData = Icons.local_shipping;
        iconColor = Colors.orange.shade800;
        break;
      case 'bus':
        iconData = Icons.airport_shuttle;
        iconColor = Colors.purple.shade800;
        break;
      default:
        iconData = Icons.miscellaneous_services;
        iconColor = Colors.grey.shade600;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 30),
    );
  }
}

// ====================================================================
// APP DRAWER (Stateless)
// ====================================================================

class AppDrawer extends StatelessWidget {
  final String? name;
  final String? email;
  final String role;

  const AppDrawer({super.key, this.name, this.email, required this.role});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  // Logic to display initials (e.g., 'GU' for Guest User or 'P' for Priya)
                  (name != null && name!.isNotEmpty)
                      ? name!
                            .trim()
                            .split(' ')
                            .map((e) => e.isNotEmpty ? e[0] : '')
                            .take(2)
                            .join()
                            .toUpperCase()
                      : role.isNotEmpty
                      ? role[0].toUpperCase()
                      : 'U',
                  style: const TextStyle(fontSize: 22, color: Colors.blue),
                ),
              ),
              accountName: Text(
                name ?? 'Guest User', // Display fetched name
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              accountEmail: Text(
                email ?? 'guest@vehicalapp.com', // Display fetched email
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              otherAccountsPictures: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    role, // Display fetched role
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            _DrawerTile(
              icon: Icons.person_outline,
              title: 'Profile',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  // Added 'const' to ProfileScreen constructor
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.feedback_outlined,
              title: 'Feedback',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  // Added 'const' to FeedbackScreen constructor
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FeedbackScreen()),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.info_outline,
              title: 'About Application',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  // Added 'const' to AboutAppScreen constructor
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutAppScreen()),
                  );
                });
              },
            ),
            _DrawerTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  // Added 'const' to PrivacyPolicyScreen constructor
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                });
              },
            ),
            const Spacer(),
            const Divider(height: 0),
            _DrawerTile(
              icon: Icons.logout,
              title: 'Logout',
              iconColor: Colors.red,
              onTap: () async {
                // Perform Firebase Logout
                await FirebaseAuth.instance.signOut();

                Navigator.pop(context);
                // Navigate to login and remove all previous routes
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ====================================================================
// DRAWER TILE (Stateful for hover effect)
// ====================================================================

class _DrawerTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
  });

  @override
  State<_DrawerTile> createState() => _DrawerTileState();
}

class _DrawerTileState extends State<_DrawerTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: _hover ? Colors.blue.withOpacity(0.06) : Colors.transparent,
        child: ListTile(
          leading: Icon(
            widget.icon,
            color: widget.iconColor ?? (_hover ? Colors.blue : null),
          ),
          title: Text(
            widget.title,
            style: TextStyle(
              fontWeight: _hover ? FontWeight.w600 : FontWeight.w500,
              color: _hover ? Colors.blue : null,
            ),
          ),
          trailing: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _hover ? 1 : 0,
            child: const Icon(Icons.chevron_right, color: Colors.blue),
          ),
          onTap: widget.onTap,
        ),
      ),
    );
  }
}
