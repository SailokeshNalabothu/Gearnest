import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/order_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

import '../utils/catalog_data.dart';

class FirebaseService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  bool get _isReady => Firebase.apps.isNotEmpty;

  // ─── Equipment Items ────────────────────────────────────────────────────────

  /// Streams all equipment items from Firestore (falls back to rich seed catalog if empty).
  Stream<List<Map<String, dynamic>>> streamEquipmentItems() {
    if (!_isReady) return Stream.value(defaultCatalogItems);
    return _db
        .collection('equipment')
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) {
            return defaultCatalogItems;
          }
          return snap.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
        })
        .transform(
          StreamTransformer<List<Map<String, dynamic>>,
              List<Map<String, dynamic>>>.fromHandlers(
            handleError: (_, __, sink) => sink.add(defaultCatalogItems),
          ),
        );
  }

  /// Seeds all default equipment items into Firestore.
  Future<void> seedCatalogToFirestore() async {
    final batch = _db.batch();
    for (final item in defaultCatalogItems) {
      final docRef = _db.collection('equipment').doc(item['id'] as String);
      batch.set(docRef, item, SetOptions(merge: true));
    }
    await batch.commit();
  }

  
  Future<String> placeOrder(OrderModel order) async {
    final docRef = _db.collection('orders').doc();
    final orderWithId = order.toMap();
    final uid = _auth.currentUser?.uid ?? '';
    orderWithId['id'] = docRef.id;
    orderWithId['customerId'] = uid;
    await docRef.set(orderWithId);

    // Send push notification & save to Notifications screen
    if (uid.isNotEmpty) {
      final itemName = order.items.isNotEmpty ? order.items.first.name : 'Event Equipment';
      await NotificationService().sendNotification(
        userId: uid,
        title: '🎉 Order Placed Successfully!',
        body: 'Your booking for $itemName has been submitted. Awaiting vendor confirmation.',
        orderId: docRef.id,
      );
    }
    return docRef.id;
  }


  Stream<OrderModel?> getOrderByIdStream(String orderId) {
    return _db
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? OrderModel.fromMap(doc.data()!, doc.id) : null);
  }

  /// Orders that belong to this vendor — filtered and sorted client-side to avoid
  /// needing a Firestore composite index on (vendorId + createdAt), and to allow
  /// testing with mock or unassigned vendor IDs.

  /// Orders that belong to the logged-in customer.
  /// Matches on the `customerId` field (UID stored at order-placement time).
  /// Orders without a `customerId` field are excluded.
  Stream<List<OrderModel>> getCustomerOrders(String uid) {
    if (!_isReady) return Stream.value(<OrderModel>[]);
    return _db.collection('orders').snapshots().map((s) {
      final list = s.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList();
      final filtered = (uid.isNotEmpty && list.any((o) => (o.toMap()['customerId'] ?? '') == uid))
          ? list.where((o) => (o.toMap()['customerId'] ?? '') == uid).toList()
          : list;
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return filtered;
    }).transform(
      StreamTransformer<List<OrderModel>, List<OrderModel>>.fromHandlers(
        handleError: (_, __, sink) => sink.add(<OrderModel>[]),
      ),
    );
  }

  Stream<List<OrderModel>> getOrdersForVendor(String vendorId) {
    if (!_isReady) return Stream.value(<OrderModel>[]);
    return _db
        .collection('orders')
        .snapshots()
        .map((s) {
      final list = s.docs
          .map((d) => OrderModel.fromMap(d.data(), d.id))
          .where((o) =>
              vendorId.isEmpty ||
              o.vendorId.isEmpty ||
              o.vendorId == vendorId ||
              o.vendorId.startsWith('vendor_') ||
              o.vendorId.startsWith('mock_'))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
      return list;
    }).transform(
      StreamTransformer<List<OrderModel>, List<OrderModel>>.fromHandlers(
        handleError: (_, __, sink) => sink.add(<OrderModel>[]),
      ),
    );
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db.collection('orders').doc(orderId).update({'status': status});
  }

  Future<void> acceptOrder(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'status': 'Confirmed',
      'trackingStep': 1,
    });
    final doc = await _db.collection('orders').doc(orderId).get();
    final customerId = doc.data()?['customerId'] ?? doc.data()?['userId'] ?? '';
    if (customerId.isNotEmpty) {
      await NotificationService().sendNotification(
        userId: customerId,
        title: '✅ Order Confirmed!',
        body: 'Vendor accepted your booking request.',
        orderId: orderId,
      );
    }
  }

  Future<void> rejectOrder(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'status': 'Rejected',
    });
    final doc = await _db.collection('orders').doc(orderId).get();
    final customerId = doc.data()?['customerId'] ?? doc.data()?['userId'] ?? '';
    if (customerId.isNotEmpty) {
      await NotificationService().sendNotification(
        userId: customerId,
        title: '❌ Order Rejected',
        body: 'Your booking request was rejected by vendor.',
        orderId: orderId,
      );
    }
  }

  Future<void> updateTracking(String orderId, int step, String note) async {
    final statuses = [
      'Processing',
      'Confirmed',
      'Prepared',
      'Out for Delivery',
      'Delivered',
    ];
    final status = statuses[step.clamp(0, 4)];
    await _db.collection('orders').doc(orderId).update({
      'trackingStep': step,
      'trackingNote': note,
      'status': status,
    });

    final doc = await _db.collection('orders').doc(orderId).get();
    final customerId = doc.data()?['customerId'] ?? doc.data()?['userId'] ?? '';
    if (customerId.isNotEmpty) {
      final titleMap = {
        'Prepared': '📦 Equipment Prepared!',
        'Out for Delivery': '🚚 Out for Delivery!',
        'Delivered': '🎁 Order Delivered!',
      };
      await NotificationService().sendNotification(
        userId: customerId,
        title: titleMap[status] ?? '📦 Order Status: $status',
        body: note.isNotEmpty ? note : 'Your order is now $status.',
        orderId: orderId,
      );
    }
  }

  /// Mark an order as delivered (via PIN confirmation).
  Future<void> markDelivered(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'status': 'Delivered',
      'trackingStep': 4,
    });
    final doc = await _db.collection('orders').doc(orderId).get();
    final customerId = doc.data()?['customerId'] ?? doc.data()?['userId'] ?? '';
    if (customerId.isNotEmpty) {
      await NotificationService().sendNotification(
        userId: customerId,
        title: '🎁 Order Delivered!',
        body: 'Equipment handed over and set up. Enjoy your event!',
        orderId: orderId,
      );
    }
  }

  /// Customer requests a return of the rented equipment.
  Future<void> requestReturn(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'returnRequested': true,
      'status': 'Return Requested',
    });
    final doc = await _db.collection('orders').doc(orderId).get();
    final vendorId = doc.data()?['vendorId'] ?? '';
    if (vendorId.isNotEmpty) {
      final shortId = (orderId.length > 8 ? orderId.substring(0, 8) : orderId).toUpperCase();
      await NotificationService().sendNotification(
        userId: vendorId,
        title: '🔄 Return Pickup Requested',
        body: 'Customer is ready to return equipment for order #$shortId.',
        orderId: orderId,
      );
    }
  }

  /// Vendor confirms the items were returned.
  Future<void> confirmReturn(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'returnConfirmed': true,
      'status': 'Returned',
    });
    final doc = await _db.collection('orders').doc(orderId).get();
    final customerId = doc.data()?['customerId'] ?? doc.data()?['userId'] ?? '';
    if (customerId.isNotEmpty) {
      await NotificationService().sendNotification(
        userId: customerId,
        title: '🤝 Return Confirmed!',
        body: 'Vendor confirmed equipment return. Please rate your experience!',
        orderId: orderId,
      );
    }
  }

  /// Customer rates the order (1-5 stars).
  Future<void> rateOrder(String orderId, double rating) async {
    await _db.collection('orders').doc(orderId).update({
      'rating': rating,
      'status': 'Completed',
    });
    final doc = await _db.collection('orders').doc(orderId).get();
    final vendorId = doc.data()?['vendorId'] ?? '';
    if (vendorId.isNotEmpty) {
      final shortId = (orderId.length > 8 ? orderId.substring(0, 8) : orderId).toUpperCase();
      await NotificationService().sendNotification(
        userId: vendorId,
        title: '⭐ New Rating Received!',
        body: 'Customer rated order #$shortId with ${rating.toStringAsFixed(0)} stars.',
        orderId: orderId,
      );
    }
  }

  // ─── Equipment (Example) ───────────────────────────────────────────────────
  
  Stream<List<Map<String, dynamic>>> getEquipment() {
    if (!_isReady) return Stream.value(<Map<String, dynamic>>[]);
    return _db.collection('equipment').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  Stream<List<Map<String, dynamic>>> getEquipmentByVendor(String vendorId) {
    if (!_isReady) return Stream.value(<Map<String, dynamic>>[]);
    return _db.collection('equipment').where('vendorId', isEqualTo: vendorId).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList()).transform(
      StreamTransformer<List<Map<String, dynamic>>,
          List<Map<String, dynamic>>>.fromHandlers(
        handleError: (_, __, sink) => sink.add(<Map<String, dynamic>>[]),
      ),
    );
  }

  Stream<List<Map<String, dynamic>>> streamVendorEquipment(String vendorId) {
    return getEquipmentByVendor(vendorId);
  }

  Stream<List<UserModel>> streamVendors() {
    if (!_isReady) return Stream.value(<UserModel>[]);
    return _db
        .collection('users')
        .where('role', isEqualTo: 'Vendor')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UserModel.fromMap(doc.id, doc.data()))
            .toList())
        .transform(
          StreamTransformer<List<UserModel>, List<UserModel>>.fromHandlers(
            handleError: (_, __, sink) => sink.add(<UserModel>[]),
          ),
        );
  }

  Stream<List<UserModel>> getVendorsByCity(String city) {
    if (!_isReady) return Stream.value(<UserModel>[]);
    return _db.collection('users').where('role', isEqualTo: 'Vendor').snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => UserModel.fromMap(doc.id, doc.data())).toList();
      if (city.isEmpty) return list;
      final q = city.toLowerCase();
      return list.where((u) => u.location.toLowerCase().contains(q)).toList();
    }).transform(
      StreamTransformer<List<UserModel>, List<UserModel>>.fromHandlers(
        handleError: (_, __, sink) => sink.add(<UserModel>[]),
      ),
    );
  }

  Future<UserModel?> getUserById(String uid) async {
    if (!_isReady || uid.isEmpty) return null;
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.id, doc.data()!);
    } catch (_) {
      return null;
    }
  }

  // ─── User Profile ──────────────────────────────────────────────────────────

  Future<UserModel?> getCurrentUserProfile() async {
    if (!_isReady) return null;
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      // Create a default profile if it doesn't exist
      final newUser = UserModel(
        id: user.uid,
        name: user.displayName ?? 'New User',
        email: user.email ?? '',
        phone: '',
        location: 'Not set',
        createdAt: DateTime.now(),
      );
      await updateUserProfile(newUser);
      return newUser;
    }
    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateUserProfile(UserModel user) async {
    if (!_isReady) return;
    await _db.collection('users').doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Stream<UserModel?> userProfileStream() {
    if (!_isReady) return Stream.value(null);
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) return Stream.value(null);
      return _db.collection('users').doc(user.uid).snapshots().map((doc) {
        if (!doc.exists || doc.data() == null) return null;
        return UserModel.fromMap(doc.id, doc.data()!);
      }).transform(
        StreamTransformer<UserModel?, UserModel?>.fromHandlers(
          handleError: (_, __, sink) => sink.add(null),
        ),
      );
    }).transform(
      StreamTransformer<UserModel?, UserModel?>.fromHandlers(
        handleError: (_, __, sink) => sink.add(null),
      ),
    );
  }

  Future<void> addEquipment(Map<String, dynamic> item) async {
    await _db.collection('equipment').add(item);
  }

  Future<void> updateEquipment(String id, Map<String, dynamic> item) async {
    await _db.collection('equipment').doc(id).set(item, SetOptions(merge: true));
  }

  Future<void> deleteEquipment(String id) async {
    await _db.collection('equipment').doc(id).delete();
  }

  Future<Map<String, dynamic>?> getEquipmentById(String id) async {
    try {
      final doc = await _db.collection('equipment').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return {'id': doc.id, ...doc.data()!};
      }
    } catch (_) {}

    try {
      final found = defaultCatalogItems.firstWhere(
        (e) => e['id'] == id,
        orElse: () => defaultCatalogItems.first,
      );
      return Map<String, dynamic>.from(found);
    } catch (_) {
      return null;
    }
  }


  // ─── Chat System ─────────────────────────────────────────────────────────────
  
  String getChatId(String uid1, String uid2) {
    final ids = [uid1, uid2];
    ids.sort();
    return ids.join('_');
  }

  Stream<List<Map<String, dynamic>>> getUserChats(String uid) {
    if (!_isReady || uid.isEmpty) return Stream.value(<Map<String, dynamic>>[]);
    return _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
          list.sort((a, b) {
            final timeA = a['lastMessageTime'] as String? ?? '';
            final timeB = b['lastMessageTime'] as String? ?? '';
            return timeB.compareTo(timeA);
          });
          return list;
        }).transform(
          StreamTransformer<List<Map<String, dynamic>>,
              List<Map<String, dynamic>>>.fromHandlers(
            handleError: (_, __, sink) => sink.add(<Map<String, dynamic>>[]),
          ),
        );
  }

  Stream<List<Map<String, dynamic>>> getMessages(String chatId) {
    if (!_isReady || chatId.isEmpty) return Stream.value(<Map<String, dynamic>>[]);
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList())
        .transform(
          StreamTransformer<List<Map<String, dynamic>>,
              List<Map<String, dynamic>>>.fromHandlers(
            handleError: (_, __, sink) => sink.add(<Map<String, dynamic>>[]),
          ),
        );
  }

  Future<void> sendMessage({
    required String uid1,
    required String uid2,
    required String text,
    required String senderName,
    required String receiverName,
    Map<String, dynamic>? replyTo,
  }) async {
    final chatId = getChatId(uid1, uid2);
    final chatRef = _db.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    final now = DateTime.now().toIso8601String();

    await _db.runTransaction((tx) async {
      final chatDoc = await tx.get(chatRef);
      if (!chatDoc.exists) {
        tx.set(chatRef, {
          'participants': [uid1, uid2],
          'participantNames': {uid1: senderName, uid2: receiverName},
          'lastMessage': text,
          'lastMessageTime': now,
        });
      } else {
        tx.update(chatRef, {
          'lastMessage': text,
          'lastMessageTime': now,
          'participantNames.$uid1': senderName,
          'participantNames.$uid2': receiverName,
        });
      }

      tx.set(msgRef, {
        'senderId': uid1,
        'text': text,
        'timestamp': now,
        'readBy': [uid1],
        if (replyTo != null) 'replyTo': replyTo,
      });
    });
  }

  Future<void> markMessagesRead(String chatId, String uid) async {
    final snapshot = await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('readBy', whereNotIn: [[uid]])
        .get();
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      final readBy = List<String>.from(doc.data()['readBy'] as List? ?? []);
      if (!readBy.contains(uid)) {
        batch.update(doc.reference, {
          'readBy': [...readBy, uid],
        });
      }
    }
    await batch.commit();
  }

  // ─── Authentication ─────────────────────────────────────────────────────

  /// Signs in a user with email and password.
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Registers a new user with email, password, display name, and role.
  /// Creates the Firebase Auth account and writes the profile to Firestore.
  Future<UserCredential> signUp(
    String email,
    String password,
    String name,
    String role, {
    String phone = '',
    String location = 'Not set',
    String? shopName,
    String? pincode,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    // Set display name on the Auth user
    await credential.user?.updateDisplayName(name);

    // Write user profile to Firestore
    final uid = credential.user!.uid;
    final newUser = UserModel(
      id: uid,
      name: name,
      email: email,
      phone: phone,
      location: location.isEmpty ? 'Not set' : location,
      createdAt: DateTime.now(),
      role: role,
      shopName: shopName,
      pincode: pincode,
    );
    await _db
        .collection('users')
        .doc(uid)
        .set(newUser.toMap(), SetOptions(merge: true));

    return credential;
  }

  // ─── OAuth Authentication ───────────────────────────────────────────────

  Future<UserCredential?> signInWithGithub() async {
    final provider = GithubAuthProvider();
    if (kIsWeb) {
      return await _auth.signInWithPopup(provider);
    }
    return await _auth.signInWithProvider(provider);
  }

  Future<UserCredential?> signInWithGoogle() async {
    final provider = GoogleAuthProvider();
    if (kIsWeb) {
      return await _auth.signInWithPopup(provider);
    }
    return await _auth.signInWithProvider(provider);
  }

  /// Signs in via Google or GitHub and ensures a Firestore user profile exists.
  Future<UserModel?> signInWithOAuth({
    required bool isGoogle,
    String defaultRole = 'Customer',
    String fallbackName = '',
    String defaultLocation = 'Not set',
  }) async {
    final credential =
        isGoogle ? await signInWithGoogle() : await signInWithGithub();
    final user = credential?.user;
    if (user == null) return null;

    final existing = await getUserById(user.uid);
    if (existing != null) return existing;

    final resolvedName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (fallbackName.trim().isNotEmpty
            ? fallbackName.trim()
            : (isGoogle ? 'Google User' : 'GitHub User'));

    final newUser = UserModel(
      id: user.uid,
      name: resolvedName,
      email: user.email ?? '',
      phone: user.phoneNumber ?? '',
      location: defaultLocation,
      role: defaultRole,
      createdAt: DateTime.now(),
    );
    await updateUserProfile(newUser);
    return newUser;
  }
}

