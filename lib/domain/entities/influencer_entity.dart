class InfluencerEntity {
  const InfluencerEntity({
    required this.id,
    required this.title,
    required this.platform,
    required this.genres,
    required this.followers,
    required this.createdBy,
    required this.isActive,
    this.imageUrl,
    this.biography,
    this.seenUsers = const [],
  });

  final String id;
  final String title;
  final String platform;
  final List<String> genres;
  final int followers;
  final String createdBy;
  final bool isActive;
  final String? imageUrl;
  final String? biography;
  final List<String> seenUsers;
}
