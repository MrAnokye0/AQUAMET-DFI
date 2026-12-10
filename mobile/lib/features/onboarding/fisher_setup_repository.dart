import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'fisher_setup.dart';

class FisherSetupRepository {
  FisherSetupRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// True if another account already owns this number (e.g. +233240000000).
  Future<bool> isPhoneTaken({required String uid, required String phone}) async {
    final doc = await _db
        .collection('phone_index')
        .doc(phone)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return false;
    return doc.data()?['uid'] != uid;
  }

  /// Saves the canoe and updates the user's profile in one batch.
  Future<void> save({required String uid, required FisherSetup setup}) async {
    final batch = _db.batch();
    final canoeRef = _db.collection('canoes').doc();
    batch.set(canoeRef, {
      'ownerUid': uid,
      'name': setup.canoeName,
      'registrationNo': setup.registration,
      'boatType': setup.boatType.name,
      'captainName': setup.captain,
      'crew': [for (final c in setup.crew) {'name': c}],
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_db.collection('phone_index').doc(setup.phone), {
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db.collection('users').doc(uid),
      {
        'name': setup.name,
        'phone': setup.phone,
        'landingSiteName': setup.landingSite,
        'canoeId': canoeRef.id,
        'gear': setup.gear.toList(),
        'usualFish': setup.fish.toList(),
        'customFish': setup.customFish,
        'onboardingComplete': true,
      },
      SetOptions(merge: true),
    );
    // Offline-first: wait briefly for the server, then let Firestore sync later.
    final pending = batch.commit();
    unawaited(pending.catchError((Object e) => debugPrint('SYNC ERROR: $e')));
    try {
      await pending.timeout(const Duration(seconds: 6));
    } on TimeoutException {
      debugPrint('Saved on this phone; will sync when online');
    }
  }
}