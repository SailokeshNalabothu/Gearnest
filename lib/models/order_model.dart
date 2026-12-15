import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _parseOrderDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return DateTime.now();
}

class OrderModel {
  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String city;
  final String zip;
  final String eventName;
  final String specialInstructions;
  final List<OrderItem> items;
  final double total;
  final String status;
  final DateTime createdAt;
  // Vendor-facing fields
  final String vendorId;
  final int trackingStep;   // 0=Placed,1=Confirmed,2=Prepared,3=Out for Delivery,4=Delivered
  final String trackingNote;
  // Return & Rating fields
  final bool returnRequested;
  final bool returnConfirmed;
  final double rating; // 0 = not yet rated, 1-5 = star rating

  OrderModel({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.city,
    required this.zip,
    required this.eventName,
    required this.specialInstructions,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
    this.vendorId = '',
    this.trackingStep = 0,
    this.trackingNote = '',
    this.returnRequested = false,
    this.returnConfirmed = false,
    this.rating = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'city': city,
      'zip': zip,
      'eventName': eventName,
      'specialInstructions': specialInstructions,
      'items': items.map((x) => x.toMap()).toList(),
      'total': total,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'vendorId': vendorId,
      'trackingStep': trackingStep,
      'trackingNote': trackingNote,
      'returnRequested': returnRequested,
      'returnConfirmed': returnConfirmed,
      'rating': rating,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    final rawItems = map['items'];
    final itemsList = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((x) => OrderItem.fromMap(Map<String, dynamic>.from(x)))
            .toList()
        : <OrderItem>[];
    return OrderModel(
      id: id,
      customerName: map['customerName'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      zip: map['zip'] ?? '',
      eventName: map['eventName'] ?? '',
      specialInstructions: map['specialInstructions'] ?? '',
      items: itemsList,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'Processing',
      createdAt: _parseOrderDateTime(map['createdAt']),
      vendorId: map['vendorId'] ?? '',
      trackingStep: (map['trackingStep'] as num?)?.toInt() ?? 0,
      trackingNote: map['trackingNote'] ?? '',
      returnRequested: map['returnRequested'] == true,
      returnConfirmed: map['returnConfirmed'] == true,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final int days;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.days,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'days': days,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      name: map['name'] ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      days: (map['days'] as num?)?.toInt() ?? 1,
    );
  }
}
