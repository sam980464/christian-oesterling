class UserEntity {
  const UserEntity({
    required this.uid,
    required this.username,
    required this.email,
    this.coins = 0,
    this.paidInfluencers = const [],
  });

  final String uid;
  final String username;
  final String email;
  final int coins;
  final List<String> paidInfluencers;
}
