import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _buildProductTile(
    BuildContext context,
    String name,
    String price,
    String id,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(price, style: const TextStyle(color: Colors.green)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // PUSH: navigate to detail, passing the product name
          Navigator.pushNamed(
            context,
            '/product-detail',
            arguments: {
              'productId': id,
              'productName': name,
              'price': double.parse(
                price.replaceAll('₹', '').replaceAll(',', ''),
              ),
              'imageUrl': 'https://picsum.photos/400/300?random=${id.hashCode}',
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_document),
            onPressed: () => Navigator.pushNamed(context, '/form'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildProductTile(
            context,
            'Wireless Headphones',
            '₹1,299',
            'headphones',
          ),
          _buildProductTile(context, 'Smart Watch', '₹4,999', 'watch'),
          _buildProductTile(context, 'Running Shoes', '₹2,499', 'shoes'),
          _buildProductTile(context, 'USB-C Cable', '₹399', 'cable'),
          _buildProductTile(context, 'Phone Stand', '₹599', 'stand'),
          _buildProductTile(context, 'Screen Protector', '₹299', 'protector'),
        ],
      ),
    );
  }
}
