import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vehicalapp/payment_gateway_screen.dart';

const List<String> manualImageUrls = [
  'https://static.vecteezy.com/system/resources/previews/021/217/129/non_2x/headlight-for-cars-trucks-and-buses-png.png',
  'https://tse2.mm.bing.net/th/id/OIP.ERaEuNBer8Xg2cEF3cC-fgHaHa?rs=1&pid=ImgDetMain&o=7&rm=3',
  'https://i.ebayimg.com/images/g/Zf8AAOSwRl9jBXoX/s-l500.jpg',
  'https://bizimages.withfloats.com/actual/b79ce7f14e8e440794fb1a146e4a7782.jpg',
];
const String defaultVehicleImage =
    'https://static.vecteezy.com/system/resources/previews/021/217/129/non_2x/headlight-for-cars-trucks-and-buses-png.png';

const Map<String, dynamic> firebaseConfig = {
  "apiKey": "AIzaSyBlcgyl9m_8iCbiVofWsCUZYLawer7ilT0",
  "appId": "1:1040371388002:android:c892224d594b3b",
  "messagingSenderId": "1040371388002",
  "projectId": "service-e20dd",
  "storageBucket": "service-e20dd.appspot.com",
};

class AuthService {
  static Future<User?> getCurrentUser() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    if (FirebaseAuth.instance.currentUser == null) {
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: "testuser@example.com",
          password: "password",
        );
      } catch (e) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: "testuser@example.com",
          password: "password",
        );
      }
    }
    return FirebaseAuth.instance.currentUser;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: firebaseConfig["apiKey"]!,
      appId: firebaseConfig["appId"]!,
      messagingSenderId: firebaseConfig["messagingSenderId"]!,
      projectId: firebaseConfig["projectId"]!,
      storageBucket: firebaseConfig["storageBucket"]!,
    ),
  );
  await AuthService.getCurrentUser();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'User Shopping App',
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        useMaterial3: true,
      ),
      routes: {
        '/checkout': (context) => const CheckoutScreen(
          productId: '',
          shopkeeperUId: '',
          productName: '',
          shopkeeperUID: '',
        ),
      },
      home: const Shopping(),
    );
  }
}

class Product {
  final String id;
  final String title;
  final String description;
  final List<String> images;
  final double price;
  final String category;
  final String company;
  final String model;
  final double tax;
  final String vehicleType;
  final String shopkeeperUId;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.images,
    required this.price,
    required this.category,
    required this.company,
    required this.model,
    required this.tax,
    required this.vehicleType,
    required this.shopkeeperUId,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final int index = doc.reference.id.hashCode % manualImageUrls.length;
    final String imageForProduct = manualImageUrls[index];

    return Product(
      id: doc.id,
      title: data['productName'] ?? 'No Title',
      description: data['description'] ?? 'No Description',
      images: [imageForProduct],
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      category: data['category'] ?? 'N/A',
      company: data['company'] ?? 'N/A',
      model: data['model'] ?? 'N/A',
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      vehicleType: data['vehicleType'] ?? 'N/A',
      shopkeeperUId: data['shopkeeperUId'] ?? 'unknown_shopkeeper',
    );
  }
}

class Shopping extends StatefulWidget {
  const Shopping({super.key});
  @override
  State<Shopping> createState() => _ShoppingState();
}

class _ShoppingState extends State<Shopping> {
  String _searchQuery = '';

  void _updateSearchQuery(String query) {
    setState(() {
      _searchQuery = query.toLowerCase().trim();
    });
  }

  List<Product> _filterProducts(List<Product> products) {
    if (_searchQuery.isEmpty) {
      return products;
    }
    return products.where((product) {
      final titleLower = product.title.toLowerCase();
      final descriptionLower = product.description.toLowerCase();
      final categoryLower = product.category.toLowerCase();
      final companyLower = product.company.toLowerCase();
      final modelLower = product.model.toLowerCase();
      final vehicleTypeLower = product.vehicleType.toLowerCase();

      return titleLower.contains(_searchQuery) ||
          descriptionLower.contains(_searchQuery) ||
          categoryLower.contains(_searchQuery) ||
          companyLower.contains(_searchQuery) ||
          modelLower.contains(_searchQuery) ||
          vehicleTypeLower.contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              HomeHeader(onSearchChanged: _updateSearchQuery),
              const DiscountBanner(),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error fetching products'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No products found'));
                  }

                  final allProducts = snapshot.data!.docs
                      .map((doc) => Product.fromFirestore(doc))
                      .toList();

                  final filteredProducts = _filterProducts(allProducts);

                  if (filteredProducts.isEmpty && _searchQuery.isNotEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40.0),
                        child: Text(
                          'No products match your search query.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      PopularProducts(products: filteredProducts),
                      const SizedBox(height: 20),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeHeader extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;
  const HomeHeader({super.key, required this.onSearchChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: SearchField(onChanged: onSearchChanged)),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const SearchField({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF979797).withOpacity(0.1),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide.none,
        ),
        hintText: "Search product, company, or category",
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }
}

class DiscountBanner extends StatelessWidget {
  const DiscountBanner({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF4A3298),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text.rich(
        TextSpan(
          style: TextStyle(color: Colors.white),
          children: [
            TextSpan(text: "A Summer Surprise\n"),
            TextSpan(
              text: "Cashback 20%",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class PopularProducts extends StatelessWidget {
  final List<Product> products;
  const PopularProducts({super.key, required this.products});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: products.isEmpty
              ? const SizedBox.shrink()
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.7,
                  ),
                  itemBuilder: (context, index) =>
                      ProductCard(product: products[index]),
                ),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  void _showProductDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return ProductDetailsCard(product: product);
      },
    );
  }

  String get _firstImageUrl {
    if (product.images.isNotEmpty &&
        product.images[0] is String &&
        (product.images[0] as String).isNotEmpty) {
      return product.images[0] as String;
    }
    return defaultVehicleImage;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _firstImageUrl;

    return GestureDetector(
      onTap: () => _showProductDetails(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.02,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF979797).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Image.network(imageUrl, fit: BoxFit.cover)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "₹${product.price.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF7643),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProductDetailsCard extends StatelessWidget {
  final Product product;
  const ProductDetailsCard({super.key, required this.product});

  String get _firstImageUrl {
    if (product.images.isNotEmpty &&
        product.images[0] is String &&
        (product.images[0] as String).isNotEmpty) {
      return product.images[0] as String;
    }
    return defaultVehicleImage;
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.normal,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _firstImageUrl;
    final bool isValidProduct = product.price > 0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 200,
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Image.network(imageUrl, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                product.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "Price: ₹${product.price.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF7643),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Category', product.category),
              _buildDetailRow('Company', product.company),
              _buildDetailRow('Model', product.model),
              _buildDetailRow('Vehicle Type', product.vehicleType),
              _buildDetailRow('Tax Rate', "${product.tax.toStringAsFixed(0)}%"),
              const SizedBox(height: 16),
              const Text(
                "Description:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                product.description,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isValidProduct
                    ? () {
                        Navigator.of(context).pop();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(
                              productId: product.id,
                              shopkeeperUId: product.shopkeeperUId,
                              productName: product.title,
                              shopkeeperUID: '',
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7643),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isValidProduct ? "Buy Now" : "Invalid Product",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
