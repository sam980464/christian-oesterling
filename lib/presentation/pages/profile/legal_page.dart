import 'package:flutter/material.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final items = [
      (Icons.article_outlined, l10n.legalTerms),
      (Icons.privacy_tip_outlined, l10n.legalPrivacy),
      (Icons.cookie_outlined, l10n.legalCookie),
      (Icons.check_circle_outline, l10n.legalCookieConsent),
      (Icons.gavel_outlined, l10n.legalNotice),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: Text(l10n.legalPageTitle),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.white,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final (icon, title) = items[index];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openSection(context, title, l10n.legalContentSoon),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 18),
                child: Row(
                  children: [
                    Icon(icon, color: const Color(0xFFC3228E), size: 24),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: Colors.black38),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openSection(BuildContext context, String title, String placeholder) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _LegalSectionPage(title: title, content: placeholder),
      ),
    );
  }
}

class _LegalSectionPage extends StatelessWidget {
  final String title;
  final String content;

  const _LegalSectionPage({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            content,
            style: const TextStyle(fontSize: 15, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
