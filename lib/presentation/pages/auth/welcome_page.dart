import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:music_swap/widgets/app_header_widget.dart';
import 'package:music_swap/widgets/app_footer_widget.dart';

import '../../../presentation/viewmodels/auth_viewmodel.dart';
import '../music/music_swipe_page.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usernameAsync = ref.watch(
      authStreamProvider.select((u) => u.value?.displayName),
    );

    // Show loader only on first load
    if (usernameAsync == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(version: 'V1.0'),
            const Expanded(child: MusicSwipePage()),
          ],
        ),
      ),
      bottomNavigationBar: MusicSwipeFooter(
        activeIndex: 0,
        onHeart: () {},
        onChat: () {},
        onAdd: () {},
        onTrophy: () {},
        onVolume: () {},
      ),
    );
  }
}
