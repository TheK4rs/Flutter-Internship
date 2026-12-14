
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore;

  ProfileRepository(this._firestore);

  Future<void> saveProfile(User user) async {
    final document = _firestore
        .collection('profiles')
        .doc(user.uid);

    final existing = await document.get();
    final oldData = existing.data();

    final existingUsername = oldData?['username'] as String?;

    final username = existingUsername != null &&
            existingUsername.isNotEmpty
        ? existingUsername
        : (user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : user.email?.split('@').first ?? 'user');

    final providers = user.providerData
        .map((provider) => provider.providerId)
        .toList();

    final data = <String, dynamic>{
      'uid': user.uid,
      'username': username,
      'email': user.email,
      'photoUrl': user.photoURL,
      'providers': providers,
      'lastLogin': FieldValue.serverTimestamp(),
    };

    if (!existing.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }

    await document.set(data, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    return _firestore
        .collection('profiles')
        .doc(uid)
        .snapshots()
        .map((snapshot) => snapshot.data());
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(FirebaseFirestore.instance);
});

final profileProvider =
    StreamProvider.family<Map<String, dynamic>?, String>((ref, uid) {
  return ref.watch(profileRepositoryProvider).watchProfile(uid);
});
