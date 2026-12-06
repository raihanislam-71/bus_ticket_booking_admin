import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../firebase_options.dart';
import '../constants/firebase_endpoints.dart';

/// Handles Firebase Authentication and admin role records in `admins`.
class AdminAuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> get _adminsRef =>
      _db.collection(FirebaseEndpoints.collectionAdmins);

  /// Signs in an admin or active counter admin via Firebase Auth,
  /// then verifies their role and active status in `admins/{uid}`.
  Future<({bool isMainAdmin, String name, String role, String initials})>
  signIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      throw const FormatException('Enter both email and password.');
    }

    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw FormatException(_mapAuthError(e));
    }

    final uid = cred.user?.uid;
    if (uid == null) throw const FormatException('Authentication failed.');

    final doc = await _adminsRef.doc(uid).get();
    var data = doc.data();
    if (!doc.exists || data == null) {
      try {
        final bootstrapData = {
          'uid': uid,
          'email': cleanEmail,
          'counterName': 'Main Admin',
          'role': 'main_admin',
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        await _adminsRef.doc(uid).set(bootstrapData);
        data = bootstrapData;
      } on FirebaseException {
        await _auth.signOut();
        throw const FormatException('This account does not have admin access.');
      }
    }
    if (data['isActive'] == false) {
      await _auth.signOut();
      throw const FormatException('This admin account is paused.');
    }
    final isMain = data['role'] == 'main_admin';
    final name = (data['counterName'] as String?) ?? 'Admin';
    return (
      isMainAdmin: isMain,
      name: name,
      role: isMain ? 'Main Admin' : 'Sub Admin',
      initials: isMain ? 'MA' : 'SA',
    );
  }

  /// Creates a counter admin in Firebase Auth using a secondary app instance
  /// so the currently signed-in Main Admin remains authenticated.
  Future<String> createCounterAdmin({
    required String counterName,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    FirebaseApp? secondary;
    try {
      secondary = await Firebase.initializeApp(
        name: 'admin_creator_${DateTime.now().millisecondsSinceEpoch}',
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final uid = cred.user!.uid;
      await _adminsRef.doc(uid).set({
        'uid': uid,
        'email': cleanEmail,
        'counterName': counterName.trim(),
        'role': 'sub_admin',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await secondaryAuth.signOut();
      return uid;
    } finally {
      await secondary?.delete();
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCounterAdmins() =>
      _adminsRef.where('role', isEqualTo: 'sub_admin').snapshots();

  Future<void> updateCounterAdmin(
    String uid, {
    String? counterName,
    bool? isActive,
  }) async {
    final payload = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (counterName != null) payload['counterName'] = counterName.trim();
    if (isActive != null) payload['isActive'] = isActive;
    await _adminsRef.doc(uid).update(payload);
  }

  Future<void> signOut() => _auth.signOut();

  String _mapAuthError(FirebaseAuthException e) => switch (e.code) {
    'invalid-email' => 'Enter a valid email address.',
    'wrong-password' || 'invalid-credential' => 'Invalid email or password.',
    'user-not-found' => 'No admin account found for this email.',
    'email-already-in-use' => 'An account already exists with this email.',
    'weak-password' => 'Password must be at least 6 characters.',
    _ => e.message ?? 'Authentication failed.',
  };
}
