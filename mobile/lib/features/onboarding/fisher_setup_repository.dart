import 'package:cloud_firestore/cloud_firestore.dart';

import 'fisher_setup.dart';

class FisherSetupRepository {
  FisherSetupRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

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
    batch.set(
      _db.collection('users').doc(uid),
      {
        'name': setup.name,
        'landingSiteName': setup.landingSite,
        'canoeId': canoeRef.id,
        'gear': setup.gear.toList(),
        'usualFish': setup.fish.toList(),
        'onboardingComplete': true,
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}