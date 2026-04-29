import 'dart:typed_data';
import '../entities/ad_entity.dart';

abstract interface class IAdRepository {
  Stream<List<AdEntity>> streamAdsForLocation(AdLocation location);

  Future<void> saveAd({
    required String title,
    required Uint8List? imageBytes,
    required AdLocation location,
    required String createdBy,
  });
}
