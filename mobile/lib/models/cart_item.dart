import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'productId': product.id,
      'productName': product.name,
      'unitPrice': product.price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}
