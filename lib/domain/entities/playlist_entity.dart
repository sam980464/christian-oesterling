class PlaylistEntity {
  const PlaylistEntity({
    required this.id,
    required this.createdBy,
    required this.ownerUid,
    required this.isActive,
    this.data = const {},
  });

  final String id;
  final String createdBy;
  final String ownerUid;
  final bool isActive;
  final Map<String, dynamic> data;
}
