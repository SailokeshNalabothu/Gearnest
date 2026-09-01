import 'package:flutter/foundation.dart';

class CartItem {
  final String id;
  final String name;
  final double price; // Base unit price
  int qty;
  int days;
  int hours; // 0 if full-day, or 1-24 if hourly
  final String rentalType; // 'hourly' or 'daily'
  final String emoji;
  final String vendorId;
  final String imageUrl;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.qty = 1,
    this.days = 1,
    this.hours = 0,
    this.rentalType = 'daily',
    this.emoji = '🎪',
    required this.vendorId,
    this.imageUrl = '',
  });

  double get itemTotal {
    if (rentalType == 'hourly' && hours > 0) {
      return price * qty * hours;
    }
    return price * qty * (days > 0 ? days : 1);
  }

  String get durationLabel {
    if (rentalType == 'hourly' && hours > 0) {
      return '$hours Hour${hours > 1 ? 's' : ''}';
    }
    return '$days Day${days > 1 ? 's' : ''} (24h pass)';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'qty': qty,
      'days': days,
      'hours': hours,
      'rentalType': rentalType,
      'emoji': emoji,
      'vendorId': vendorId,
      'imageUrl': imageUrl,
      'itemTotal': itemTotal,
    };
  }
}

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  void addItem(CartItem item) {
    final index = _items.indexWhere((element) => element.id == item.id && element.rentalType == item.rentalType);
    if (index >= 0) {
      _items[index].qty += item.qty;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void updateQty(String id, int delta) {
    final index = _items.indexWhere((element) => element.id == id);
    if (index >= 0) {
      final newQty = _items[index].qty + delta;
      if (newQty >= 1) {
        _items[index].qty = newQty;
        notifyListeners();
      }
    }
  }

  void updateDays(String id, int days) {
    final index = _items.indexWhere((element) => element.id == id);
    if (index >= 0) {
      if (days >= 1) {
        _items[index].days = days;
        notifyListeners();
      }
    }
  }

  void updateHours(String id, int hours) {
    final index = _items.indexWhere((element) => element.id == id);
    if (index >= 0) {
      if (hours >= 1 && hours <= 24) {
        _items[index].hours = hours;
        notifyListeners();
      }
    }
  }

  void removeItem(String id) {
    _items.removeWhere((element) => element.id == id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.itemTotal);
  double get tax => subtotal * 0.1;
  double get total => subtotal + tax;
}
