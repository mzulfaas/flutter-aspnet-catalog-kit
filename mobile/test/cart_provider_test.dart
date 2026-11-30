import 'package:flutter_test/flutter_test.dart';
import 'package:catalog_mobile_client/models/product.dart';
import 'package:catalog_mobile_client/providers/cart_provider.dart';

void main() {
  group('CartProvider Unit Tests', () {
    late CartProvider cart;
    const testProduct = Product(
      id: 1,
      name: 'ProGasket 75 Pro',
      description: 'Mechanical Keyboard',
      price: 189.0,
      category: 'Keyboards',
      imageUrl: 'https://example.com/keyboard.jpg',
    );

    setUp(() {
      cart = CartProvider();
    });

    test('Initial cart should be empty', () {
      expect(cart.itemCount, 0);
      expect(cart.totalAmount, 0.0);
      expect(cart.items.isEmpty, true);
    });

    test('Adding a product increases count and calculates total amount', () {
      cart.addItem(testProduct);

      expect(cart.itemCount, 1);
      expect(cart.totalAmount, 189.0);
      expect(cart.isInCart(1), true);
    });

    test('Adding the same product twice increases quantity rather than adding duplicate entry', () {
      cart.addItem(testProduct);
      cart.addItem(testProduct);

      expect(cart.items.length, 1);
      expect(cart.itemCount, 2);
      expect(cart.totalAmount, 378.0);
    });

    test('removeSingleItem decrements quantity before removing item', () {
      cart.addItem(testProduct);
      cart.addItem(testProduct);
      expect(cart.itemCount, 2);

      cart.removeSingleItem(testProduct.id);
      expect(cart.itemCount, 1);
      expect(cart.isInCart(testProduct.id), true);

      cart.removeSingleItem(testProduct.id);
      expect(cart.itemCount, 0);
      expect(cart.isInCart(testProduct.id), false);
    });

    test('clear wipes all items from cart', () {
      cart.addItem(testProduct);
      cart.clear();

      expect(cart.itemCount, 0);
      expect(cart.items.isEmpty, true);
    });
  });

  group('Product Model JSON Serialization', () {
    test('Product.fromJson parses valid map correctly', () {
      final json = {
        'id': 101,
        'name': 'Samsung T7 Shield 2TB',
        'description': 'Portable SSD',
        'price': 169.99,
        'category': 'Storage',
        'imageUrl': 'https://example.com/ssd.jpg',
        'rating': 4.9,
        'stockCount': 15,
      };

      final product = Product.fromJson(json);

      expect(product.id, 101);
      expect(product.name, 'Samsung T7 Shield 2TB');
      expect(product.price, 169.99);
      expect(product.inStock, true);
      expect(product.category, 'Storage');
    });
  });
}
