import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Auth instance
  static FirebaseAuth get auth => _auth;

  // Firestore instance
  static FirebaseFirestore get firestore => _firestore;

  // Collections
  static CollectionReference get usersCollection =>
      _firestore.collection('users');

  static CollectionReference get restaurantsCollection =>
      _firestore.collection('restaurants');

  static CollectionReference get menuItemsCollection =>
      _firestore.collection('menu_items');

  static CollectionReference get ordersCollection =>
      _firestore.collection('orders');

  // Address sub-collection for a user
  static CollectionReference addressesCollection(String userId) =>
      usersCollection.doc(userId).collection('addresses');

  // Current user
  static User? get currentUser => _auth.currentUser;

  static String? get currentUserId => _auth.currentUser?.uid;

  // Initialize Firebase
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      print('✅ Firebase initialized successfully');
    } catch (e) {
      print('❌ Firebase initialization error:  $e');
      rethrow;
    }
  }
}
