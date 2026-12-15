import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'web_notification_stub.dart' if (dart.library.html) 'web_notification_web.dart' as web_notif;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  StreamSubscription? _orderSubscription;
  StreamSubscription<User?>? _authSubscription;
  final Map<String, String> _lastKnownStatuses = {};
  bool _initialized = false;

  /// Initialize system notification permissions and start listening for order updates
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await requestPermission();
    if (Firebase.apps.isEmpty) return;

    listenToOrderUpdates();
    _authSubscription?.cancel();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        if (user == null) {
          _orderSubscription?.cancel();
          _orderSubscription = null;
          _lastKnownStatuses.clear();
        } else {
          listenToOrderUpdates();
        }
      },
      onError: (Object e) {
        debugPrint('Notification auth listener error: $e');
      },
    );
  }

  /// Request browser/mobile push notification permissions
  Future<bool> requestPermission() async {
    try {
      if (kIsWeb) {
        return await web_notif.requestWebNotificationPermission();
      }
    } catch (e) {
      debugPrint('Notification permission request error: $e');
    }
    return true;
  }

  /// Display a system / push notification (works like Zomato / WhatsApp even in background/off mode)
  void showSystemNotification({required String title, required String body}) {
    try {
      if (kIsWeb) {
        web_notif.showWebNotification(title, body);
      }
    } catch (e) {
      debugPrint('Error triggering push notification: $e');
    }
  }

  /// Save notification to Firestore collection so it appears on Notifications Page
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'order_update',
    String? orderId,
  }) async {
    if (Firebase.apps.isEmpty) return;
    try {
      await _db.collection('notifications').add({
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'orderId': orderId,
        'read': false,
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Show native mobile/desktop system push popup
      showSystemNotification(title: title, body: body);
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  /// Real-time listener for order status changes to send push alerts automatically
  void listenToOrderUpdates() {
    if (Firebase.apps.isEmpty) return;
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    _orderSubscription?.cancel();
    _orderSubscription = _db
        .collection('orders')
        .where('customerId', isEqualTo: currentUser.uid)
        .snapshots()
        .listen(
      (snapshot) {
        for (final doc in snapshot.docs) {
          final data = doc.data();
          final orderId = doc.id;
          final status = data['status'] as String? ?? 'Processing';
          final items = data['items'] as List<dynamic>? ?? [];
          final itemName = items.isNotEmpty ? (items.first['name'] ?? 'Equipment') : 'Equipment';

          if (_lastKnownStatuses.containsKey(orderId)) {
            final oldStatus = _lastKnownStatuses[orderId];
            if (oldStatus != status) {
              _handleStatusChange(
                userId: currentUser.uid,
                orderId: orderId,
                status: status,
                itemName: itemName,
              );
            }
          }
          _lastKnownStatuses[orderId] = status;
        }
      },
      onError: (Object e) {
        debugPrint('Order update listener error: $e');
      },
    );
  }

  void _handleStatusChange({
    required String userId,
    required String orderId,
    required String status,
    required String itemName,
  }) {
    String title = 'Order Update';
    String body = 'Your order #$orderId status changed to $status.';

    switch (status) {
      case 'Processing':
      case 'Placed':
        title = '🎉 Order Confirmed!';
        body = 'Your booking for $itemName has been placed successfully.';
        break;
      case 'Confirmed':
        title = '✅ Vendor Accepted Order!';
        body = 'The vendor confirmed your booking for $itemName.';
        break;
      case 'Prepared':
        title = '📦 Equipment Prepared!';
        body = '$itemName package is ready for delivery.';
        break;
      case 'Out for Delivery':
        title = '🚚 Out for Delivery!';
        body = '$itemName is on the way to your venue address.';
        break;
      case 'Delivered':
        title = '🎁 Order Delivered!';
        body = 'Your equipment $itemName has been delivered and set up.';
        break;
      case 'Return Requested':
        title = '🔄 Return Requested';
        body = 'Return request for $itemName sent to vendor. Awaiting pickup.';
        break;
      case 'Returned':
        title = '🤝 Return Confirmed!';
        body = 'Vendor picked up $itemName. Please rate your experience!';
        break;
      case 'Completed':
        title = '⭐ Order Completed!';
        body = 'Thank you for using GearNest for your event.';
        break;
      case 'Rejected':
        title = '❌ Order Rejected';
        body = 'Your order for $itemName was rejected by the vendor.';
        break;
    }

    sendNotification(
      userId: userId,
      title: title,
      body: body,
      orderId: orderId,
    );
  }

  /// Stream of saved notifications for a user (for the Notifications screen)
  Stream<List<Map<String, dynamic>>> getUserNotifications(String userId) {
    if (Firebase.apps.isEmpty || userId.isEmpty) {
      return Stream.value(<Map<String, dynamic>>[]);
    }
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      list.sort((a, b) {
        final aTime = a['createdAt'] as String? ?? '';
        final bTime = b['createdAt'] as String? ?? '';
        return bTime.compareTo(aTime);
      });
      return list;
    }).handleError((_) => <Map<String, dynamic>>[]);
  }

  void dispose() {
    _orderSubscription?.cancel();
    _authSubscription?.cancel();
  }
}
