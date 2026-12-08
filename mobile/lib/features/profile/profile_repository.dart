import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { fisher, agent, member }

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return UserProfile(
      uid: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == d['role'],
        orElse: () => UserRole.member,
      ),
    );
  }
}

class ProfileRepository {
  ProfileRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<UserProfile?> watch(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((s) => s.exists ? UserProfile.fromDoc(s) : null);
  }

  Future<void> create({
    required String uid,
    required String name,
    required String email,
    required UserRole role,
  }) {
    return _db.collection('users').doc(uid).set({
      'name': name.trim(),
      'email': email,
      'role': role.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}