import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.username,
    required super.email,
    super.coins,
    super.paidInfluencers,
  });

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel(
      uid: doc.id,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      coins: data['coins'] ?? 0,
      paidInfluencers: List<String>.from(data['paidInfluencers'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'username': username,
        'email': email,
        'coins': coins,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
