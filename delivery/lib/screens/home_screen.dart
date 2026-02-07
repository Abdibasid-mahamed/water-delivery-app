import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:provider/provider.dart';
import 'order_screen.dart';
import 'profile_screen.dart';
import 'menu_screen.dart';
import 'order_history_screen.dart';
import '../providers/order_provider.dart';
import '../models/order_model.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final bool _isDarkMode = false;
  final ZoomDrawerController _drawerController = ZoomDrawerController();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _buildHomeContent(),
      OrderScreen(
        onOrderPlaced: () {
          setState(() {
            _currentIndex = 3; // Switch to Orders tab (index 3)
          });
        },
      ),
      _buildProductsGrid(),
      const OrderHistoryScreen(),
      ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ZoomDrawer(
      controller: _drawerController,
      menuScreen: MenuScreen(
        onMenuItemSelected: (index) {
          setState(() => _currentIndex = index);
          _drawerController.close?.call();
        },
      ),
      mainScreen: _buildMainScreen(),
      borderRadius: 40.0,
      showShadow: true,
      angle: -12.0,
      slideWidth: MediaQuery.of(context).size.width * 0.75,
      menuBackgroundColor: const Color(0xFF1B242D),
      mainScreenScale: 0.1,
      duration: const Duration(milliseconds: 350),
    );
  }

  Widget _buildMainScreen() {
    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor:
            _isDarkMode ? Colors.black : const Color(0xFFF8F9FA),
        appBar: _buildCustomAppBar(),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: _buildBottomNavbar(),
      ),
    );
  }

  // Custom App Bar
  PreferredSizeWidget _buildCustomAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.menu,
                  color: Color(0xFF006D5B),
                  size: 30,
                ),
                onPressed: () => _drawerController.toggle?.call(),
              ),
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Delivery to",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.red, size: 14),
                      Text(
                        " Mogadishu, Somalia",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _currentIndex = 4; // Switch to Profile tab
                  });
                },
                child: const CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF006D5B),
                  backgroundImage: AssetImage("images/lovew.webp"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Home Page Content
  Widget _buildHomeContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          _buildHeroBanner(),
          _buildSectionHeader("Water Categories"),
          _buildWaterCategoryGrid(),
          _buildSectionHeader("Popular Products"),
          Consumer<OrderProvider>(
            builder: (context, orderProvider, child) {
              final displayProducts = orderProvider.products.take(4).toList();
              return SizedBox(
                height: 280,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 16),
                  itemCount: displayProducts.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 170,
                      margin: const EdgeInsets.only(right: 15),
                      child: ProductCard(
                        product: displayProducts[index],
                        onAddToCart: () {
                          final orderProviderLocal =
                              Provider.of<OrderProvider>(context,
                                  listen: false);
                          orderProviderLocal.addOrder(
                            OrderItemModel(
                              id: displayProducts[index].id,
                              name: displayProducts[index].name,
                              price: displayProducts[index].price,
                              image: displayProducts[index].imageUrl ??
                                  'images/5.png',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${displayProducts[index].name} added to cart'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: const Color(0xFF006D5B),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: "Search ",
            prefixIcon: const Icon(Icons.search, color: Color(0xFF006D5B)),
            fillColor: Colors.white,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF006D5B), Color(0xFF00A68C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "FRESH WATER\nDELIVERY",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Order Now",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Image.asset(
              'images/lovew.webp',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.water_drop, color: Colors.white, size: 50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterCategoryGrid() {
    final categories = [
      {'name': 'CAAFI ', 'image': 'images/1.jpg'},
      {'name': ' JIMA', 'image': 'images/2.jpg'},
      {'name': 'BOTTLE', 'image': 'images/8.jpg'},
      {'name': ' CAAG', 'image': 'images/4.png'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _currentIndex = 2;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(categories[index]['image'] as String),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    categories[index]['name'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          GestureDetector(
            onTap: () {
              setState(() => _currentIndex = 2);
            },
            child: const Text(
              "See All",
              style: TextStyle(color: Color(0xFF006D5B), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavbar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      height: 70, 
      decoration: BoxDecoration(
        color: const Color(0xFF1B242D),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
           BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navbarItem(0, Icons.home, "Home"),
          _navbarItem(2, Icons.grid_view, "Product"),
          _navbarItem(1, Icons.shopping_cart, "Cart"),
          _navbarItem(3, Icons.shopping_bag, "Orders"),
          _navbarItem(4, Icons.person, "Profile"),
        ],
      ),
    );

  }

  Widget _navbarItem(int index, IconData icon, String label) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                color: const Color(0xFF006D5B),

                borderRadius: BorderRadius.circular(15),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ?  Colors.white : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsGrid() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'All Products',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Consumer<OrderProvider>(
                  builder: (context, orderProvider, child) {
                    return Text(
                      '${orderProvider.products.length} items available',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, orderProvider, child) {
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemCount: orderProvider.products.length,
                  itemBuilder: (context, index) {
                    final product = orderProvider.products[index];
                    return ProductCard(
                      product: product,
                      onAddToCart: () {
                        orderProvider.addOrder(
                          OrderItemModel(
                            id: product.id,
                            name: product.name,
                            price: product.price,
                            image: product.imageUrl ?? 'images/5.png',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.name} added to cart'),
                            duration: const Duration(seconds: 1),
                            backgroundColor: const Color(0xFF006D5B),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}  
