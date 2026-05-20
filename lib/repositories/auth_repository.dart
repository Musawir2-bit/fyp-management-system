import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Auth + user profile repository.
class AuthRepository {
  AuthRepository({
    AuthService? authService,
    FirebaseFirestore? firestore,
  })  : _auth = authService ?? AuthService(),
        _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthService _auth;
  final FirebaseFirestore _firestore;

  /// Raw Firebase auth stream — used to refresh navigation on sign-in/out.
  Stream<User?> get authStateChanges => _auth.authStateChanges;

  Stream<UserModel?> get currentUserStream {
    return _auth.authStateChanges.asyncExpand((user) {
      if (user == null) return Stream.value(null);
      return watchUser(user.uid);
    });
  }

  UserModel? get currentFirebaseUser {
    final u = _auth.currentUser;
    if (u == null) return null;
    return null; // Use provider for full profile
  }

  String? get currentUserId => _auth.currentUser?.uid;

  Stream<UserModel?> watchUser(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel> signIn(String email, String password) async {
    final cred = await _auth.signIn(email: email, password: password);
    final user = await getUser(cred.user!.uid);
    if (user == null) {
      throw const AuthException('User profile not found. Please contact support.');
    }
    return user;
  }

  Future<UserModel> signUp(SignUpData data) async {
    final cred = await _auth.signUp(email: data.email, password: data.password);
    await _auth.updateDisplayName(data.fullName);

    final user = UserModel(
      id: cred.user!.uid,
      email: data.email.trim(),
      fullName: data.fullName.trim(),
      role: data.role,
      department: data.department,
      phone: data.phone,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.id)
        .set(user.toMap());

    return user;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> resetPassword(String email) => _auth.resetPassword(email);

  Future<void> updateProfile(UserModel user) async {
    await _firestore.collection(AppConstants.usersCollection).doc(user.id).update({
      'fullName': user.fullName,
      'department': user.department,
      'phone': user.phone,
      'photoUrl': user.photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _auth.updateDisplayName(user.fullName);
  }

  Future<void> updatePassword(String newPassword) => _auth.updatePassword(newPassword);
}
