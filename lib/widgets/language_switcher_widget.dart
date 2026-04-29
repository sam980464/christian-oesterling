import 'package:flutter/material.dart';
import 'package:music_swap/app.dart'; // to access MusicMarketApp.setLocale

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);

    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.language, color: Colors.black87),
      onSelected: (Locale locale) {
        MusicMarketApp.setLocale(context, locale);
      },
      itemBuilder: (context) => [
        _buildMenuItem(context, currentLocale, const Locale('en'), "English"),
        _buildMenuItem(context, currentLocale, const Locale('de'), "Deutsch"),
      ],
    );
  }

  PopupMenuItem<Locale> _buildMenuItem(
    BuildContext context,
    Locale currentLocale,
    Locale value,
    String label,
  ) {
    final bool isSelected = currentLocale.languageCode == value.languageCode;

    return PopupMenuItem<Locale>(
      value: value,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.pink : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
