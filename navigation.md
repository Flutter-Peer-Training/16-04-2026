🧠 Concept 1 — The Navigator Stack: How Flutter Manages Screens
Flutter manages screens using a stack data structure. The first screen is at the bottom. Every time you navigate to a new screen, it is placed on top of the stack (push). When you tap the back button, the top screen is removed (pop). This is exactly how a stack of papers works — you always interact with the topmost one.

💡 ANALOGY	Imagine a stack of index cards on your desk. The bottom card is your home screen. Every time you open a new screen, you place a new card on top. When you press back, you pick up and throw away the top card, revealing the card below. You can never skip a card — you must go through them in order.

The Three Core Navigation Methods — All in One Annotated Example:
// ── PUSH: Go to a new screen (put a new card on the stack) ──────────
// The current screen stays in memory below — back button returns to it
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ProductDetailScreen(productId: '123'),
  ),
);
 
// ── POP: Go back (remove the top card) ───────────────────────────────
// Can only be called from a screen that was pushed (has a previous screen)
Navigator.pop(context);
 
// POP with a return value — send data BACK to the previous screen
Navigator.pop(context, 'item_added');  // returns a String
 
// ── PUSH REPLACEMENT: Go to new screen AND remove the current one ────
// Use for: Login → Home (you don't want back to go to Login again)
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => HomeScreen()),
);
 
// ── PUSH AND REMOVE UNTIL: Go to a screen and clear ALL previous screens
// Use for: Logout → clear the whole back stack → go to Login
Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (context) => LoginScreen()),
  (Route<dynamic> route) => false,  // false = remove everything
);
 
// ── CAN POP: Check if there's a screen below before popping ─────────
if (Navigator.canPop(context)) {
  Navigator.pop(context);
} else {
  // We're at the root — can't go back any further
}










Complete 2-Screen App — Build This Live in Class:
// ════ main.dart ════════════════════════════════════════════════════════
void main() => runApp(MaterialApp(home: HomeScreen()));
 
// ════ home_screen.dart ══════════════════════════════════════════════════
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Products'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildProductTile(context, 'Wireless Headphones', '₹1,299', 'headphones'),
          _buildProductTile(context, 'Smart Watch', '₹4,999', 'watch'),
          _buildProductTile(context, 'Running Shoes', '₹2,499', 'shoes'),
        ],
      ),
    );
  }
 
  Widget _buildProductTile(BuildContext context, String name, String price, String id) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(price, style: TextStyle(color: Colors.green)),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // PUSH: navigate to detail, passing the product name
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(
                productName: name,
                price: price,
              ),
            ),
          );
        },
      ),
    );
  }
}
 
// ════ product_detail_screen.dart ═══════════════════════════════════════
class ProductDetailScreen extends StatelessWidget {
  // Data comes IN through the constructor
  final String productName;
  final String price;
 
  const ProductDetailScreen({
    super.key,
    required this.productName,
    required this.price,
  });
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(productName),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(productName,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(price,
              style: TextStyle(fontSize: 22, color: Colors.green, fontWeight: FontWeight.bold)),
            SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: Text('← Back to Products', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

🧠 Concept 2 — Passing Data Forward AND Getting Data Back
Passing data to the next screen is easy — just use the constructor. Getting data BACK from a screen you pushed requires the async/await pattern because Navigator.push() returns a Future that resolves when the screen is popped.

Pattern: Screen A pushes Screen B and waits for a result:
// ── Screen A: Push Screen B and wait for its result ──────────────────
// Notice: this function must be 'async' because we use 'await'
Future<void> _openColorPicker() async {
  // push() returns a Future<T?> — it resolves when the pushed screen pops
  final String? selectedColor = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (context) => ColorPickerScreen()),
  );
 
  // After pop(), execution continues here
  // selectedColor is null if user pressed back without selecting
  if (selectedColor != null) {
    setState(() => _currentColor = selectedColor);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selected: $selectedColor')),
    );
  }
}
 
// ── Screen B: Pop and send data back ─────────────────────────────────
ElevatedButton(
  onPressed: () => Navigator.pop(context, 'Deep Purple'),  // sends 'Deep Purple' back
  child: Text('Select Deep Purple'),
)
 
// ── Full example: Passing a complex object ─────────────────────────────
// Define a data model first (in a real app this would be a separate file)
class CartItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;
  const CartItem({required this.productId, required this.name,
                  required this.quantity, required this.price});
}
 
// Pass the full object to the next screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => CartItemDetailScreen(item: myCartItem),
  ),
);
 
// Receive it in the detail screen
class CartItemDetailScreen extends StatelessWidget {
  final CartItem item;
  const CartItemDetailScreen({super.key, required this.item});
  // Use item.name, item.price etc. in build()
}

🚀 PRO TIP	Always check for null after awaiting Navigator.push(). The user might press the Android back button without sending any data — in that case the Future resolves with null. Forgetting this check causes null pointer crashes.

🧠 Concept 3 — Named Routes: Cleaner Navigation Architecture
As an app grows, calling Navigator.push() with MaterialPageRoute() everywhere becomes messy. Named routes let you define all your screens in one central place (in MaterialApp), then navigate using just a string like '/product-detail'. This is like having a phone directory — instead of memorising everyone's number, you just look up their name.

Step 1 — Register routes in MaterialApp:
MaterialApp(
  title: 'ShopApp',
  initialRoute: '/',   // which route to show first
  routes: {
    // route name → function that returns the screen Widget
    '/':              (context) => HomeScreen(),
    '/products':      (context) => ProductListScreen(),
    '/product-detail':(context) => ProductDetailScreen(),
    '/cart':          (context) => CartScreen(),
    '/checkout':      (context) => CheckoutScreen(),
    '/order-confirm': (context) => OrderConfirmationScreen(),
    '/profile':       (context) => ProfileScreen(),
    '/settings':      (context) => SettingsScreen(),
    '/login':         (context) => LoginScreen(),
  },
  // onUnknownRoute: handles typos in route names (like a 404 page)
  onUnknownRoute: (settings) => MaterialPageRoute(
    builder: (context) => NotFoundScreen(),
  ),
)



Step 2 — Navigate using route names:
// ── Simple navigation ─────────────────────────────────────────────────
Navigator.pushNamed(context, '/products');
 
// ── With arguments (pass data via arguments map) ──────────────────────
Navigator.pushNamed(
  context,
  '/product-detail',
  arguments: {
    'productId': 'SKU-001',
    'productName': 'Wireless Headphones',
    'price': 1299.0,
    'imageUrl': 'https://picsum.photos/400/300',
  },
);
 
// ── Receive arguments in the destination screen ────────────────────────
class ProductDetailScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Extract the arguments map
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
 
    final String productId   = args['productId'];
    final String productName = args['productName'];
    final double price       = args['price'];
    final String imageUrl    = args['imageUrl'];
 
    return Scaffold(
      appBar: AppBar(title: Text(productName)),
      body: Column(
        children: [
          Image.network(imageUrl, height: 250, fit: BoxFit.cover,
            errorBuilder: (c,e,s) => Container(height:250, color:Colors.grey.shade200,
              child: Icon(Icons.image, size:80, color:Colors.grey))),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text(productName, style: TextStyle(fontSize:24, fontWeight:FontWeight.bold)),
                Text('₹${price.toStringAsFixed(0)}',
                  style: TextStyle(fontSize:20, color:Colors.green, fontWeight:FontWeight.bold)),
              ]
            ),
          ),
        ],
      ),
    );
  }
}

🧠 Concept 4 — Auth Flow Navigation Patterns
Real apps have two separate navigation flows: the auth flow (Login/Register) and the main app flow (Home/Profile/Cart). Once a user logs in, they must NEVER be able to press back to reach the login screen again. This requires special navigation methods.

Pattern A — Login replaces itself with Home:
// When login is successful — replace Login screen with Home
// User presses Back on Home → exits the app, not back to Login ✅
void _onLoginSuccess() {
  Navigator.pushReplacementNamed(context, '/home');
}

Pattern B — Logout clears the entire stack:
// On logout: wipe everything, go back to Login
void _onLogout() {
  Navigator.pushNamedAndRemoveUntil(
    context,
    '/login',
    (Route<dynamic> route) => false,  // false = remove ALL routes
  );
}

Pattern C — Splash screen decides where to go:
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
 
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }
 
  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(Duration(seconds: 2));  // show splash for 2s
 
    // In a real app: check SharedPreferences or Firebase Auth
    final bool isLoggedIn = false;  // replace with real check
 
    // Replace splash with appropriate screen — user can't go back to splash
    Navigator.pushReplacementNamed(
      context,
      isLoggedIn ? '/home' : '/login',
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag, size: 80, color: Colors.white),
            SizedBox(height: 16),
            Text('ShopApp', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 40),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

📱 REAL APP	Every app you use has this exact pattern. WhatsApp: opens → checks if registered → routes to chat list or registration. Instagram: opens → checks if logged in → routes to feed or login. Swiggy: opens → shows splash → routes to location picker or home. The splash + auth check pattern is universal.
