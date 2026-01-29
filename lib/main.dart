// ==========================================
// MAIN.DART - Entry point of the app
// ==========================================

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Donut & Coffee Shop',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ==========================================
// MODELS - Data structures
// ==========================================

class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  final String category;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
    required this.description,
  });
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

// ==========================================
// HOME PAGE - Main screen with swiping
// ==========================================

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Sample products data
  final List<Product> products = [
    // DONUTS
    Product(
      id: '1',
      name: 'Glazed Donut',
      price: 2.99,
      image: '🍩',
      category: 'Donuts',
      description: 'Classic glazed donut with sweet coating',
    ),
    Product(
      id: '2',
      name: 'Chocolate Donut',
      price: 3.49,
      image: '🍩',
      category: 'Donuts',
      description: 'Rich chocolate donut with sprinkles',
    ),
    Product(
      id: '3',
      name: 'Strawberry Donut',
      price: 3.99,
      image: '🍩',
      category: 'Donuts',
      description: 'Fresh strawberry filled donut',
    ),
    Product(
      id: '4',
      name: 'Maple Donut',
      price: 3.49,
      image: '🍩',
      category: 'Donuts',
      description: 'Sweet maple glazed donut',
    ),
    // COFFEE
    Product(
      id: '5',
      name: 'Espresso',
      price: 2.49,
      image: '☕',
      category: 'Coffee',
      description: 'Strong shot of espresso',
    ),
    Product(
      id: '6',
      name: 'Cappuccino',
      price: 3.99,
      image: '☕',
      category: 'Coffee',
      description: 'Creamy cappuccino with foam',
    ),
    Product(
      id: '7',
      name: 'Latte',
      price: 4.49,
      image: '☕',
      category: 'Coffee',
      description: 'Smooth and creamy latte',
    ),
    Product(
      id: '8',
      name: 'Americano',
      price: 2.99,
      image: '☕',
      category: 'Coffee',
      description: 'Classic americano coffee',
    ),
  ];

  // Shopping cart
  List<CartItem> cart = [];

  // Track current page for user feedback
  int currentPage = 0;
  final PageController pageController = PageController();

  // Check if product is in cart
  bool isInCart(String productId) {
    return cart.any((item) => item.product.id == productId);
  }

  // Get cart item if exists
  CartItem? getCartItem(String productId) {
    try {
      return cart.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }

  // Add product to cart
  void addToCart(Product product) {
    setState(() {
      CartItem? existingItem = getCartItem(product.id);
      if (existingItem != null) {
        existingItem.quantity++;
      } else {
        cart.add(CartItem(product: product));
      }
    });
    
    // Show snackbar feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart!'),
        duration: const Duration(milliseconds: 800),
      ),
    );
  }

  // Remove product from cart
  void removeFromCart(String productId) {
    setState(() {
      cart.removeWhere((item) => item.product.id == productId);
    });
  }

  // Update quantity
  void updateQuantity(String productId, int newQuantity) {
    setState(() {
      CartItem? item = getCartItem(productId);
      if (item != null) {
        if (newQuantity <= 0) {
          removeFromCart(productId);
        } else {
          item.quantity = newQuantity;
        }
      }
    });
  }

  // Calculate total price
  double calculateTotal() {
    return cart.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  // Navigate to cart screen
  void goToCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cartItems: cart,
          onUpdateQuantity: updateQuantity,
          onRemoveItem: removeFromCart,
          total: calculateTotal(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donut & Coffee Shop'),
        elevation: 0,
        backgroundColor: Colors.brown[600],
        actions: [
          // Cart icon with badge showing item count
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: goToCart,
              ),
              if (cart.isNotEmpty)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${cart.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Page indicator
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              currentPage < 4 ? 'Donuts' : 'Coffee',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          // PageView for horizontal swiping
          Expanded(
            child: PageView.builder(
              controller: pageController,
              onPageChanged: (index) {
                setState(() {
                  currentPage = index;
                });
              },
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: products[index],
                  isInCart: isInCart(products[index].id),
                  onAddToCart: () => addToCart(products[index]),
                  cartItem: getCartItem(products[index].id),
                  onUpdateQuantity: (newQuantity) {
                    updateQuantity(products[index].id, newQuantity);
                  },
                );
              },
            ),
          ),

          // Bottom indicator dots
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                products.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: currentPage == index ? 12 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentPage == index 
                      ? Colors.brown[600] 
                      : Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}

// ==========================================
// PRODUCT CARD WIDGET
// ==========================================

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isInCart;
  final VoidCallback onAddToCart;
  final CartItem? cartItem;
  final Function(int) onUpdateQuantity;

  const ProductCard({
    Key? key,
    required this.product,
    required this.isInCart,
    required this.onAddToCart,
    required this.cartItem,
    required this.onUpdateQuantity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Product Image (Emoji)
            Text(
              product.image,
              style: const TextStyle(fontSize: 100),
            ),

            // Product Name
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            // Product Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                product.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Product Price
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),

            // Add to Cart Button or Quantity Controls
            if (!isInCart)
              ElevatedButton(
                onPressed: onAddToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown[600],
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Add to Cart',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              )
            else if (cartItem != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () {
                      onUpdateQuantity(cartItem!.quantity - 1);
                    },
                  ),
                  Text(
                    '${cartItem!.quantity}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      onUpdateQuantity(cartItem!.quantity + 1);
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// CART SCREEN
// ==========================================

class CartScreen extends StatelessWidget {
  final List<CartItem> cartItems;
  final Function(String, int) onUpdateQuantity;
  final Function(String) onRemoveItem;
  final double total;

  const CartScreen({
    Key? key,
    required this.cartItems,
    required this.onUpdateQuantity,
    required this.onRemoveItem,
    required this.total,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        backgroundColor: Colors.brown[600],
      ),
      body: cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '🛒',
                    style: TextStyle(fontSize: 80),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your cart is empty',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown[600],
                    ),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Cart Items List
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      CartItem item = cartItems[index];
                      return CartItemCard(
                        item: item,
                        onUpdateQuantity: (newQuantity) {
                          onUpdateQuantity(item.product.id, newQuantity);
                        },
                        onRemove: () {
                          onRemoveItem(item.product.id);
                        },
                      );
                    },
                  ),
                ),

                // Total and Checkout
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    border: Border(
                      top: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order placed successfully! 🎉'),
                              ),
                            );
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[600],
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Checkout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ==========================================
// CART ITEM CARD WIDGET
// ==========================================

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final Function(int) onUpdateQuantity;
  final VoidCallback onRemove;

  const CartItemCard({
    Key? key,
    required this.item,
    required this.onUpdateQuantity,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Product image
            Text(
              item.product.image,
              style: const TextStyle(fontSize: 50),
            ),
            const SizedBox(width: 16),

            // Product details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${item.product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),

            // Quantity controls
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () {
                    if (item.quantity > 1) {
                      onUpdateQuantity(item.quantity - 1);
                    } else {
                      onRemove();
                    }
                  },
                ),
                Text(
                  '${item.quantity}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    onUpdateQuantity(item.quantity + 1);
                  },
                ),
              ],
            ),

            // Delete button
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
