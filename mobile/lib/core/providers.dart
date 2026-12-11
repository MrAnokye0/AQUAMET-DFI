import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signed-in user, or null when signed out.
final authStateProvider = StreamProvider<User?>(
  (ref) => FirebaseAuth.instance.authStateChanges(),
);

/// Live data of the signed-in user's profile document (users/{uid}).
final userDataProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((s) => s.data());
});

/// Live data of the signed-in fisher's canoe (canoes/{canoeId}).
final canoeDataProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final canoeId = ref.watch(userDataProvider).value?['canoeId'] as String?;
  if (canoeId == null || canoeId.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('canoes')
      .doc(canoeId)
      .snapshots()
      .map((s) => s.data());
});

/// How many of the user's catches have not reached the server yet.
final pendingCatchCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(0);
  return FirebaseFirestore.instance
      .collection('catches')
      .where('fisherUid', isEqualTo: user.uid)
      .snapshots(includeMetadataChanges: true)
      .map((q) => q.docs.where((d) => d.metadata.hasPendingWrites).length);
});