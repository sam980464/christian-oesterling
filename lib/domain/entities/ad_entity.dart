enum AdLocation {
  musicSwipe1,
  musicSwipe2,
  musicSwipe3,
  addContent1,
  addContent2,
  addContent3,
  chat,
  all, // legacy / show on every slot
}

class AdEntity {
  const AdEntity({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.location,
    required this.createdBy,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String imageUrl;
  final AdLocation location;
  final String createdBy;
  final bool isActive;

  factory AdEntity.fromMap(String id, Map<String, dynamic> data) {
    return AdEntity(
      id: id,
      title: data['title'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      location: _parseLocation(data['location'] as String? ?? 'all'),
      createdBy: data['createdBy'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  static AdLocation _parseLocation(String value) => switch (value) {
        'musicSwipe1' => AdLocation.musicSwipe1,
        'musicSwipe2' => AdLocation.musicSwipe2,
        'musicSwipe3' => AdLocation.musicSwipe3,
        'addContent1' => AdLocation.addContent1,
        'addContent2' => AdLocation.addContent2,
        'addContent3' => AdLocation.addContent3,
        'chat' => AdLocation.chat,
        _ => AdLocation.all,
      };

  static String locationLabel(AdLocation loc) => switch (loc) {
        AdLocation.musicSwipe1 => 'Music Swipe – Banner 1 (top)',
        AdLocation.musicSwipe2 => 'Music Swipe – Banner 2 (Influencer section)',
        AdLocation.musicSwipe3 => 'Music Swipe – Banner 3 (Songs section)',
        AdLocation.addContent1 => 'Add Content – Banner 1 (top)',
        AdLocation.addContent2 => 'Add Content – Banner 2 (Playlist section)',
        AdLocation.addContent3 => 'Add Content – Banner 3 (Songs section)',
        AdLocation.chat => 'Chat Pages (every 4th message)',
        AdLocation.all => 'All Pages (every banner slot)',
      };

  static String locationValue(AdLocation loc) => switch (loc) {
        AdLocation.musicSwipe1 => 'musicSwipe1',
        AdLocation.musicSwipe2 => 'musicSwipe2',
        AdLocation.musicSwipe3 => 'musicSwipe3',
        AdLocation.addContent1 => 'addContent1',
        AdLocation.addContent2 => 'addContent2',
        AdLocation.addContent3 => 'addContent3',
        AdLocation.chat => 'chat',
        AdLocation.all => 'all',
      };
}
