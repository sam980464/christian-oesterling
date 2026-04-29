import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/influencer_entity.dart';

class InfluencerModel extends InfluencerEntity {
  const InfluencerModel({
    required super.id,
    required super.title,
    required super.platform,
    required super.genres,
    required super.followers,
    required super.createdBy,
    required super.isActive,
    super.imageUrl,
    super.biography,
    super.seenUsers,
  });

  factory InfluencerModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return InfluencerModel(
      id: doc.id,
      title: data['title'] ?? '',
      platform: data['platform'] ?? '',
      genres: List<String>.from(data['genre'] ?? []),
      followers: data['followers'] ?? 0,
      createdBy: data['createdBy'] ?? '',
      isActive: data['isActive'] ?? true,
      imageUrl: data['imageUrl'],
      biography: data['biography'],
      seenUsers: List<String>.from(data['seenUsers'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'platform': platform,
        'genre': genres,
        'followers': followers,
        'createdBy': createdBy,
        'isActive': isActive,
        'imageUrl': imageUrl,
        'biography': biography,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
