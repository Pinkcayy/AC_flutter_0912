class Cart {
  final int id;
  final int userId;
  final String date;
  final List<CartProductItem> products;

  Cart({
    required this.id,
    required this.userId,
    required this.date,
    required this.products,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      id: json['id'] as int,
      userId: json['userId'] as int,
      date: json['date'] as String,
      products: (json['products'] as List<dynamic>)
          .map((item) => CartProductItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date,
      'products': products.map((item) => item.toJson()).toList(),
    };
  }
}

class CartProductItem {
  final int productId;
  final int quantity;

  CartProductItem({
    required this.productId,
    required this.quantity,
  });

  factory CartProductItem.fromJson(Map<String, dynamic> json) {
    return CartProductItem(
      productId: json['productId'] as int,
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
    };
  }
}

