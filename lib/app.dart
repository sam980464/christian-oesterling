import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class MusicMarketApp extends StatefulWidget {
  const MusicMarketApp({super.key});

  static void setLocale(BuildContext context, Locale locale) {
    context
        .findAncestorStateOfType<_MusicMarketAppState>()
        ?.changeLocale(locale);
  }

  @override
  State<MusicMarketApp> createState() => _MusicMarketAppState();
}

class _MusicMarketAppState extends State<MusicMarketApp> {
  Locale _locale = const Locale('en');

  void changeLocale(Locale locale) => setState(() => _locale = locale);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MusicMarket',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
