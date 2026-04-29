import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';

import '../../data/repositories/ad_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/influencer_repository.dart';
import '../../data/repositories/music_repository.dart';
import '../../data/repositories/playlist_repository.dart';
import '../../domain/repositories/i_ad_repository.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../../domain/repositories/i_influencer_repository.dart';
import '../../domain/repositories/i_music_repository.dart';
import '../../domain/repositories/i_playlist_repository.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  // Firebase instances
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);

  // Repositories
  sl.registerLazySingleton<IAuthRepository>(
    () => AuthRepository(sl<FirebaseAuth>(), sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<IPlaylistRepository>(
    () => PlaylistRepository(sl<FirebaseFirestore>(), sl<FirebaseStorage>()),
  );
  sl.registerLazySingleton<IInfluencerRepository>(
    () => InfluencerRepository(sl<FirebaseFirestore>(), sl<FirebaseStorage>()),
  );
  sl.registerLazySingleton<IChatRepository>(
    () => ChatRepository(sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<IMusicRepository>(
    () => MusicRepository(sl<FirebaseFirestore>(), sl<FirebaseStorage>()),
  );
  sl.registerLazySingleton<IAdRepository>(
    () => AdRepository(sl<FirebaseFirestore>(), sl<FirebaseStorage>()),
  );
}
