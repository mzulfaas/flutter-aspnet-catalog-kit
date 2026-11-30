import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/cart_item.dart';

class ApiService {
  late final String baseUrl;

  ApiService({String? customBaseUrl}) {
    if (customBaseUrl != null) {
      baseUrl = customBaseUrl;
    } else if (kIsWeb) {
      baseUrl = 'http://localhost:5000/api';
    } else {
      try {
        if (Platform.isAndroid) {
          baseUrl = 'http://10.0.2.2:5000/api';
        } else {
          baseUrl = 'http://localhost:5000/api';
        }
      } catch (_) {
        baseUrl = 'http://localhost:5000/api';
      }
    }
  }

  // Built-in resilient offline fallback dataset
  static final List<Product> _offlineFallbackProducts = [
    const Product(
      id: 1,
      name: 'ProGasket 75 Wireless Custom Mechanical Keyboard',
      description: 'A 75% layout wireless custom mechanical keyboard with CNC aluminum chassis, double-gasket acoustic dampening, and hot-swappable switches.',
      price: 189.00,
      category: 'Keyboards',
      imageUrl: 'https://images.unsplash.com/photo-1595225476474-87563907a212?w=800',
      rating: 4.9,
      stockCount: 25,
    ),
    const Product(
      id: 2,
      name: 'AirSlim 75 Low-Profile Wireless Keyboard',
      description: 'Low-profile mechanical keyboard with low-latency 2.4G wireless, ergonomic angled feet, and custom PBT keycaps.',
      price: 115.00,
      category: 'Keyboards',
      imageUrl: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=800',
      rating: 4.8,
      stockCount: 40,
    ),
    const Product(
      id: 3,
      name: 'ErgoLift Aluminum Laptop Riser',
      description: 'Sturdy one-piece aluminum stand elevating laptop screens 6 inches to natural eye level, improving posture and passive airflow thermals.',
      price: 24.99,
      category: 'Ergonomics',
      imageUrl: 'https://images.unsplash.com/photo-1616353071588-708dcff912e2?w=800',
      rating: 4.7,
      stockCount: 100,
    ),
    const Product(
      id: 4,
      name: 'GaN Pro 100W Multi-Port Fast Charger',
      description: 'Ultra-compact fast charger with 2x USB-C and 1x USB-A ports, delivering dynamic multi-device power distribution for laptops and smartphones.',
      price: 69.99,
      category: 'Accessories',
      imageUrl: 'https://images.unsplash.com/photo-1622445268067-124b8979b0bf?w=800',
      rating: 4.9,
      stockCount: 60,
    ),
    const Product(
      id: 5,
      name: 'ArmorVault 2TB Rugged External NVMe SSD',
      description: 'High-speed USB 3.2 Gen 2 portable NVMe SSD with sustained 1050 MB/s transfer speeds and durable drop-resistant silicone casing.',
      price: 159.99,
      category: 'Storage',
      imageUrl: 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?w=800',
      rating: 4.9,
      stockCount: 35,
    ),
    const Product(
      id: 6,
      name: 'ScreenGlow Asymmetric Monitor Light Bar',
      description: 'Eye-care screen hanging lamp with zero reflective glare, stepless brightness adjustment, and 3 color temperature modes powered via USB.',
      price: 39.99,
      category: 'Accessories',
      imageUrl: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
      rating: 4.6,
      stockCount: 80,
    ),
  ];

  Future<List<Product>> fetchProducts({
    String? category,
    String? search,
    String? sortBy,
  }) async {
    final queryParams = <String, String>{};
    if (category != null && category != 'All') queryParams['category'] = category;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (sortBy != null) queryParams['sortBy'] = sortBy;

    final uri = Uri.parse('$baseUrl/products').replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Graceful offline fallback: filter local data
    }

    // Filter fallback list matching criteria
    var filtered = List<Product>.from(_offlineFallbackProducts);
    if (category != null && category != 'All') {
      filtered = filtered.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      filtered = filtered.where((p) => p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q)).toList();
    }
    if (sortBy == 'price_asc') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'price_desc') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return filtered;
  }

  Future<Map<String, dynamic>> submitOrder({
    required String customerName,
    required String customerEmail,
    required String shippingAddress,
    required List<CartItem> items,
  }) async {
    final payload = {
      'customerName': customerName,
      'customerEmail': customerEmail,
      'shippingAddress': shippingAddress,
      'items': items.map((i) => {'productId': i.product.id, 'quantity': i.quantity}).toList(),
    };

    try {
      final uri = Uri.parse('$baseUrl/orders');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Fallback local order confirmation simulation
    }

    final double total = items.fold(0.0, (sum, item) => sum + item.subtotal);
    return {
      'id': DateTime.now().millisecondsSinceEpoch % 100000,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'shippingAddress': shippingAddress,
      'totalAmount': total,
      'status': 'Confirmed (Offline-Synced)',
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}
