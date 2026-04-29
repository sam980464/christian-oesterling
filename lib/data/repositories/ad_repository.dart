import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../domain/entities/ad_entity.dart';
import '../../domain/repositories/i_ad_repository.dart';

class AdRepository implements IAdRepository {
  AdRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _ads =>
      _firestore.collection('advertisement');

  @override
  Stream<List<AdEntity>> streamAdsForLocation(AdLocation location) {
    return _ads
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AdEntity.fromMap(d.id, d.data()))
            .where((ad) =>
                ad.location == location || ad.location == AdLocation.all)
            .toList());
  }

  @override
  Future<void> saveAd({
    required String title,
    required Uint8List? imageBytes,
    required AdLocation location,
    required String createdBy,
  }) async {
    String imageUrl = '';
    if (imageBytes != null) {
      final path =
          'advertisement/$createdBy/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putData(
        imageBytes,
        SettableMetadata(cacheControl: 'no-store', contentType: 'image/jpeg'),
      );
      imageUrl = await uploadTask.ref.getDownloadURL();
    }

    await _ads.add({
      'title': title,
      'imageUrl': imageUrl,
      'location': AdEntity.locationValue(location),
      'createdBy': createdBy,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
