import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _checkInitialAuthState();
    _initAuthListener();
  }

  Future<void> _checkInitialAuthState() async {
    try {
      final User? firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        print('🔥 Initial auth check: User found - ${firebaseUser.email}');
        await _loadUserData(firebaseUser.uid);
      } else {
        print('🔥 Initial auth check: No user');
      }
    } catch (e) {
      print('❌ Initial auth check error: $e');
    }
  }

  void _initAuthListener() {
    _auth.authStateChanges().listen(
      (User? firebaseUser) async {
        print('🔥 Auth state changed: ${firebaseUser?.email ?? "No user"}');

        if (firebaseUser != null) {
          await _loadUserData(firebaseUser.uid);
        } else {
          _currentUser = null;
          notifyListeners();
        }
      },
      onError: (error) {
        print('❌ Auth listener error: $error');
      },
    );
  }

  Future<void> _loadUserData(String uid) async {
    try {
      print('📥 Loading user data for UID: $uid');

      final DocumentSnapshot doc =
          await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;

        if (data != null) {
          _currentUser = UserModel.fromJson({
            ...data,
            'uid': doc.id,
          });
          print('✅ User data loaded:  ${_currentUser?.name}');
          notifyListeners();
        } else {
          print('❌ User document data is null');
        }
      } else {
        print('❌ User document does not exist');
        _errorMessage = 'User data not found';
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
      _errorMessage = 'Error loading user data:  $e';
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('📝 Starting signup for: $email');

      // Create Firebase Auth user
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw Exception('Failed to create user account');
      }

      print('✅ Firebase Auth user created: ${firebaseUser.uid}');

      // Create Firestore document
      final userData = {
        'uid': firebaseUser.uid,
        'email': email,
        'name': name,
        'phone': null,
        'avatarUrl': null,
        'createdAt': FieldValue.serverTimestamp(),
      };

      print('📤 Creating Firestore document...');

      await _firestore.collection('users').doc(firebaseUser.uid).set(userData);

      print('✅ Firestore document created');

      // Verify document
      final docSnapshot =
          await _firestore.collection('users').doc(firebaseUser.uid).get();

      if (!docSnapshot.exists) {
        throw Exception('Failed to verify user document');
      }

      print('✅ Document verified');

      // Create UserModel
      final createdAt =
          (docSnapshot.data()?['createdAt'] as Timestamp?)?.toDate() ??
              DateTime.now();

      _currentUser = UserModel(
        uid: firebaseUser.uid,
        email: email,
        name: name,
        createdAt: createdAt,
      );

      _isLoading = false;
      notifyListeners();

      print('✅ Signup completed successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getAuthErrorMessage(e.code);
      print('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Signup failed: ${e.toString()}';
      print('❌ Signup error: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('🔑 Starting login for: $email');

      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Login failed - no user returned');
      }

      print('✅ Login successful:  ${credential.user!.uid}');

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getAuthErrorMessage(e.code);
      print('❌ Login error: ${e.code} - ${e.message}');
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Login failed: ${e.toString()}';
      print('❌ Login error: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('📧 Sending password reset email to: $email');

      await _auth.sendPasswordResetEmail(email: email);

      print('✅ Password reset email sent');

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _getAuthErrorMessage(e.code);
      print('❌ Password reset error: ${e.code}');
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Password reset failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      print('👋 Signing out user:  ${_currentUser?.email}');
      await _auth.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      print('❌ Sign out error: $e');
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      final updatedData = <String, dynamic>{};
      if (name != null) updatedData['name'] = name;
      if (phone != null) updatedData['phone'] = phone;
      if (avatarUrl != null) updatedData['avatarUrl'] = avatarUrl;

      await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .update(updatedData);

      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        phone: phone ?? _currentUser!.phone,
        avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Update failed: ${e.toString()}';
      print('❌ Update profile error: $e');
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email. ';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'weak-password':
        return 'Password should be at least 6 characters. ';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'operation-not-allowed':
        return 'Operation not allowed.  Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      default:
        return 'Authentication error:  $code';
    }
  }
}
