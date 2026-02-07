import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const FoodDeliveryApp(),
    ),
  );
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Delivery',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const HomeScreen(),
    );
  }
}

// Models
class Restaurant {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String deliveryTime;
  final double deliveryFee;
  final List<String> categories;

  Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.categories,
  });
}

class Food {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  Food({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });
}

class CartItem {
  final Food food;
  int quantity;

  CartItem({required this.food, this.quantity = 1});
}

class Order {
  final String id;
  final DateTime date;
  final List<CartItem> items;
  final double total;
  final String address;

  Order({
    required this.id,
    required this.date,
    required this.items,
    required this.total,
    required this.address,
  });
}

// Cart Provider
class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  List<Order> _history = [];
  String _address = "Tanlanmagan";

  List<CartItem> get items => _items;
  List<Order> get history => _history;
  String get address => _address;

  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + (item.food.price * item.quantity)) + 15000.0;
  }

  void addToCart(Food food) {
    final existing = _items.where((item) => item.food.id == food.id).firstOrNull;
    if (existing != null) {
      existing.quantity++;
    } else {
      _items.add(CartItem(food: food));
    }
    notifyListeners();
  }

  void removeFromCart(Food food) {
    final existing = _items.where((item) => item.food.id == food.id).firstOrNull;
    if (existing != null) {
      if (existing.quantity > 1) {
        existing.quantity--;
      } else {
        _items.remove(existing);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  void placeOrder() {
    if (_items.isEmpty || _address == "Tanlanmagan") return;
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      items: List.from(_items),
      total: totalPrice,
      address: _address,
    );
    _history.insert(0, order);
    clearCart();
    notifyListeners();
  }

  void setAddress(String newAddress) {
    _address = newAddress;
    notifyListeners();
  }
}

// Mock Data
final List<Restaurant> mockRestaurants = [
  Restaurant(
    id: "1",
    name: "Osh Markazi",
    imageUrl: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800",
    rating: 4.8,
    reviewCount: 1240,
    deliveryTime: "25-35 min",
    deliveryFee: 15000,
    categories: ["Milliy taomlar", "Osh"],
  ),
  Restaurant(
    id: "2",
    name: "Burger House",
    imageUrl: "https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=800",
    rating: 4.6,
    reviewCount: 890,
    deliveryTime: "20-30 min",
    deliveryFee: 10000,
    categories: ["Fast food", "Burger"],
  ),
  Restaurant(
    id: "3",
    name: "Pizza Palace",
    imageUrl: "https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800",
    rating: 4.7,
    reviewCount: 1560,
    deliveryTime: "30-40 min",
    deliveryFee: 12000,
    categories: ["Pizza", "Italian"],
  ),
];

final List<Food> mockFoods = [
  Food(id: "f1", restaurantId: "1", name: "Palov", description: "An'anaviy o'zbek palovi go'sht va sabzi bilan", price: 45000, imageUrl: "https://images.unsplash.com/photo-1631515242808-497c8241e0bb?w=600"),
  Food(id: "f2", restaurantId: "1", name: "Shashlik", description: "Mol go'shtidan shashlik", price: 25000, imageUrl: "https://images.unsplash.com/photo-1626645738305-d8d8e283ddcf?w=600"),
  Food(id: "f3", restaurantId: "2", name: "Cheese Burger", description: "Katta burger pishloq va sous bilan", price: 35000, imageUrl: "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600"),
  Food(id: "f4", restaurantId: "2", name: "Chicken Wings", description: "Qizil sousdagi tovuq qanotlari", price: 40000, imageUrl: "https://images.unsplash.com/photo-1626082927389-5bc0c9a399ca?w=600"),
  Food(id: "f5", restaurantId: "3", name: "Margherita Pizza", description: "Klassik pomidor va mozzarella", price: 65000, imageUrl: "https://images.unsplash.com/photo-1604382354936-07c5d5048c45?w=600"),
  Food(id: "f6", restaurantId: "3", name: "Pepperoni Pizza", description: "Achchiq pepperoni va pishloq", price: 75000, imageUrl: "https://images.unsplash.com/photo-1571066811602-716837d681de?w=600"),
];

// Screens
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Yetkazib berish", style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600])),
            Consumer<CartProvider>(
              builder: (context, cart, child) => Text(
                cart.address,
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
              Consumer<CartProvider>(
                builder: (context, cart, child) => cart.items.isEmpty
                    ? const SizedBox()
                    : Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(cart.items.length.toString(), style: const TextStyle(fontSize: 12, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: mockRestaurants.length,
        itemBuilder: (context, index) {
          final restaurant = mockRestaurants[index];
          return RestaurantCard(
            restaurant: restaurant,
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => RestaurantDetailScreen(restaurant: restaurant),
                  transitionsBuilder: (_, animation, __, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressScreen()));
          if (result is String) {
            Provider.of<CartProvider>(context, listen: false).setAddress(result);
          }
        },
        child: const Icon(Icons.location_on),
      ),
    );
  }
}

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;

  const RestaurantCard({super.key, required this.restaurant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        height: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CachedNetworkImage(
                imageUrl: restaurant.imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(restaurant.name, style: GoogleFonts.poppins(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  RatingBarIndicator(rating: restaurant.rating, itemSize: 20, itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber)),
                  const SizedBox(height: 4),
                  Text("${restaurant.rating} • ${restaurant.reviewCount} baho • ${restaurant.deliveryTime}", style: const TextStyle(color: Colors.white70)),
                  Text(restaurant.categories.join(" • "), style: const TextStyle(color: Colors.white60, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RestaurantDetailScreen extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantDetailScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final foods = mockFoods.where((f) => f.restaurantId == restaurant.id).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(restaurant.name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              background: CachedNetworkImage(imageUrl: restaurant.imageUrl, fit: BoxFit.cover),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Menyu", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final food = foods[index];
                return FoodItemCard(food: food);
              },
              childCount: foods.length,
            ),
          ),
        ],
      ),
    );
  }
}

class FoodItemCard extends StatelessWidget {
  final Food food;

  const FoodItemCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final cartItem = cart.items.where((item) => item.food.id == food.id).firstOrNull;
        final quantity = cartItem?.quantity ?? 0;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 6,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                child: CachedNetworkImage(imageUrl: food.imageUrl, width: 130, height: 130, fit: BoxFit.cover),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(food.name, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(food.description, style: TextStyle(color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 10),
                      Text("${food.price.toStringAsFixed(0)} so'm", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: quantity == 0
                    ? ElevatedButton(
                  onPressed: () => cart.addToCart(food),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: const StadiumBorder()),
                  child: const Text("Qo‘shish"),
                )
                    : Row(
                  children: [
                    IconButton(onPressed: () => cart.removeFromCart(food), icon: const Icon(Icons.remove_circle, color: Colors.red)),
                    Text("$quantity", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => cart.addToCart(food), icon: const Icon(Icons.add_circle, color: Colors.green)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Scaffold(
          appBar: AppBar(title: const Text("Savatcha")),
          body: cart.items.isEmpty
              ? const Center(child: Text("Savatcha bo‘sh", style: TextStyle(fontSize: 20)))
              : ListView.builder(
            itemCount: cart.items.length,
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return ListTile(
                leading: CachedNetworkImage(imageUrl: item.food.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
                title: Text(item.food.name),
                subtitle: Text("${item.food.price} x ${item.quantity} = ${(item.food.price * item.quantity).toStringAsFixed(0)} so'm"),
                trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () {
                  for (int i = 0; i < item.quantity; i++) cart.removeFromCart(item.food);
                }),
              );
            },
          ),
          bottomNavigationBar: cart.items.isNotEmpty
              ? Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Yetkazib berish", style: TextStyle(fontSize: 16)), const Text("15 000 so'm")]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Jami", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text("${cart.totalPrice.toStringAsFixed(0)} so'm", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: cart.address == "Tanlanmagan"
                        ? () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Iltimos, manzilni tanlang!")));
                    }
                        : () {
                      cart.placeOrder();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Buyurtma qabul qilindi!")));
                    },
                    child: const Text("Buyurtma berish", style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          )
              : null,
        );
      },
    );
  }
}

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Scaffold(
          appBar: AppBar(title: const Text("Buyurtmalar tarixi")),
          body: cart.history.isEmpty
              ? const Center(child: Text("Hali buyurtma yo‘q"))
              : ListView.builder(
            itemCount: cart.history.length,
            itemBuilder: (context, index) {
              final order = cart.history[index];
              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Buyurtma #${order.id.substring(0, 8)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text("Sana: ${order.date.day}.${order.date.month}.${order.date.year} ${order.date.hour}:${order.date.minute.toString().padLeft(2, '0')}"),
                      Text("Manzil: ${order.address}"),
                      Text("Jami: ${order.total.toStringAsFixed(0)} so'm"),
                      const Divider(),
                      ...order.items.map((item) => Text("• ${item.food.name} x${item.quantity}")),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  static const CameraPosition _initialPosition = CameraPosition(target: LatLng(41.311081, 69.240562), zoom: 12); // Toshkent

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manzil tanlash")),
      body: Stack(
        children: [
          GoogleMap(initialCameraPosition: _initialPosition),
          Center(child: Icon(Icons.location_pin, size: 50, color: Colors.red)),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () {
                Navigator.pop(context, "Toshkent sh., Chilonzor tumani, Gagarin ko‘chasi 45-uy");
              },
              child: const Text("Bu yerda yetkazib berish", style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}