import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signed-in user, or null when signed out.
final authStateProvider = StreamProvider<User?>(
  (ref) => FirebaseAuth.instance.authStateChanges(),
);

/// Live data of the signed-in user's profile document (users/{uid}).
final userDataProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final authState = ref.watch(authStateProvider);
  if (authState.hasError) return Stream.error(authState.error!);
  if (!authState.hasValue) return Stream<Map<String, dynamic>?>.empty();
  final user = authState.requireValue;
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((s) => s.data());
});

/// Live data of the signed-in fisher's canoe (canoes/{canoeId}).
final canoeDataProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final userData = ref.watch(userDataProvider);
  if (userData.hasError) return Stream.error(userData.error!);
  if (!userData.hasValue) return Stream<Map<String, dynamic>?>.empty();
  final canoeId = userData.requireValue?['canoeId'] as String?;
  if (canoeId == null || canoeId.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('canoes')
      .doc(canoeId)
      .snapshots()
      .map((s) => s.data());
});

/// How many of the user's catches have not reached the server yet.
final pendingCatchCountProvider = StreamProvider<int>((ref) {
  final authState = ref.watch(authStateProvider);
  if (authState.hasError) return Stream.error(authState.error!);
  if (!authState.hasValue) return Stream<int>.empty();
  final user = authState.requireValue;
  if (user == null) return Stream.value(0);
  return FirebaseFirestore.instance
      .collection('catches')
      .where('fisherUid', isEqualTo: user.uid)
      .snapshots(includeMetadataChanges: true)
      .map((q) => q.docs.where((d) => d.metadata.hasPendingWrites).length);
});
