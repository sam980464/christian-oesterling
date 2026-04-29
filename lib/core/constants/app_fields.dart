class UserFields {
  UserFields._();

  static const username = 'username';
  static const email = 'email';
  static const coins = 'coins';
  static const createdAt = 'createdAt';
  static const paidInfluencers = 'paidInfluencers';
}

class PlaylistFields {
  PlaylistFields._();

  static const createdBy = 'createdBy';
  static const ownerUid = 'ownerUid';
  static const isActive = 'isActive';
  static const deletedAt = 'deletedAt';
  static const email = 'email';
}

class InfluencerFields {
  InfluencerFields._();

  static const title = 'title';
  static const platform = 'platform';
  static const genre = 'genre';
  static const followers = 'followers';
  static const imageUrl = 'imageUrl';
  static const createdBy = 'createdBy';
  static const biography = 'biography';
  static const isActive = 'isActive';
  static const createdAt = 'createdAt';
  static const seenUsers = 'seenUsers';
  static const ownerUid = 'ownerUid';
}

class ChatFields {
  ChatFields._();

  static const participants = 'participants';
  static const lastMessage = 'lastMessage';
  static const lastMessageSender = 'lastMessageSender';
  static const updatedAt = 'updatedAt';
  static const unreadCount = 'unreadCount';
  static const influencerId = 'influencerId';
  static const ownerUsername = 'ownerUsername';
  static const createdAt = 'createdAt';
}

class MessageFields {
  MessageFields._();

  static const sender = 'sender';
  static const text = 'text';
  static const createdAt = 'createdAt';
  static const readBy = 'readBy';
}
