import 'package:flutter/material.dart';
import 'package:music_swap/core/extensions/snackbar_extension.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalLinkButton extends StatelessWidget {
  final String label;
  final String? link;

  const ExternalLinkButton({
    super.key,
    required this.label,
    required this.link,
  });

Future<void> _openUrlInNewTab(BuildContext context) async {
  if (link == null || link!.trim().isEmpty) {
    debugPrint("❌ ExternalLinkButton: Kein Link vorhanden");
    context.showSnackBar(
      "Für diese Playlist ist kein Link verfügbar."
    );
    return;
  }

  String url = link!.trim();

  if (!url.startsWith('http')) {
    url = 'https://$url';
  }

  final uri = Uri.tryParse(url);
  if (uri == null) {
    debugPrint("❌ Ungültiger URL: $url");
    context.showSnackBar(
      "Der Playlist-Link ist ungültig."
    );
    return;
  }

  try {
    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    debugPrint("❌ Link konnte nicht geöffnet werden: $e");
    context.showSnackBar(
      "Der Link konnte nicht geöffnet werden."
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = link == null || link!.trim().isEmpty;

    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
  onPressed: isDisabled
      ? () {
          context.showSnackBar(
            "Für diese Playlist ist kein Link verfügbar."
          );
        }
      : () => _openUrlInNewTab(context),
  icon: const Icon(Icons.open_in_new, size: 16),
  label: Text(label),
)

    );
  }
}
