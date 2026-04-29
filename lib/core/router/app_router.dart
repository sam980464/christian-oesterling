import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'go_router_refresh.dart';
import '../../presentation/pages/home/home.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/auth/forget_password_page.dart';
import '../../presentation/pages/auth/welcome_page.dart';
import '../../presentation/pages/playlist/create_playlist_page.dart';
import '../../presentation/pages/influencer/create_influencer_page.dart';
import '../../presentation/pages/music/add_content_page.dart';
import '../../presentation/pages/playlist/manage_playlist_page.dart';
import '../../presentation/pages/influencer/manage_influencer_page.dart';
import '../../presentation/pages/influencer/influencer_swipe_page.dart';
import '../../presentation/pages/playlist/playlist_swipe_page.dart';
import '../../presentation/pages/chat/chat_inbox_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  refreshListenable: GoRouterRefreshStream(
    FirebaseAuth.instance.authStateChanges(),
  ),
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isAuthRoute = state.uri.path == '/login' ||
        state.uri.path == '/register' ||
        state.uri.path == '/forgot-password';

    if (user == null) {
      return (state.uri.path == '/' || isAuthRoute) ? null : '/';
    } else {
      if (isAuthRoute) return '/welcome';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (_, __) => const ForgotPasswordPage(),
    ),
    GoRoute(path: '/welcome', builder: (_, __) => WelcomePage()),
    GoRoute(
      path: '/create-playlist',
      builder: (_, __) => CreatePlaylistPage(),
    ),
    GoRoute(
      path: '/create-influencer',
      builder: (_, __) => CreateInfluencerPage(),
    ),
    GoRoute(path: '/add-content', builder: (_, __) => AddContentPage()),
    GoRoute(
      path: '/manage-playlists',
      builder: (_, __) => const ManagePlaylistsPage(),
    ),
    GoRoute(
      path: '/manage-influencers',
      builder: (_, __) => const ManageInfluencersPage(),
    ),
    GoRoute(
      path: '/influencer-swipe',
      builder: (_, __) => const InfluencerSwipePage(),
    ),
    GoRoute(
      path: '/playlist-swipe',
      builder: (_, __) => const PlaylistSwipePage(),
    ),
    GoRoute(
      path: '/chat-inbox',
      builder: (_, __) => ChatInboxPage(
        currentUsername:
            FirebaseAuth.instance.currentUser?.displayName ?? 'guest',
      ),
    ),
  ],
);
