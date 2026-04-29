import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';
import 'package:music_swap/core/theme/app_gradients.dart';
import 'package:music_swap/core/widgets/common/buttons/custom_back_button.dart';
import 'package:music_swap/widgets/app_footer_widget.dart';
import 'package:music_swap/widgets/app_header_widget.dart';
import 'package:music_swap/widgets/media/cached_image.dart';

import '../../../core/di/service_locator.dart';
import '../../../domain/repositories/i_playlist_repository.dart';
import '../../../presentation/viewmodels/auth_viewmodel.dart';
import '../../../presentation/viewmodels/music_viewmodel.dart';

class ManagePlaylistsPage extends ConsumerStatefulWidget {
  const ManagePlaylistsPage({super.key});

  @override
  ConsumerState<ManagePlaylistsPage> createState() =>
      _ManagePlaylistsPageState();
}

class _ManagePlaylistsPageState extends ConsumerState<ManagePlaylistsPage> {
  String? _username;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final username =
        await ref.read(authViewModelProvider.notifier).getUsername();
    if (mounted) setState(() { _username = username; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.manageBackground,
        ),
        child: Column(
          children: [
            const AppHeader(version: 'V1.0'),
            CustomBackButton(label: context.l10n.backToHome),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: sl<IPlaylistRepository>()
                        .streamMyActivePlaylists(_username!),
                    builder: (context, snapshot) {
                      final count =
                          snapshot.hasData ? snapshot.data!.size : 0;
                      return Text(
                        context.l10n.myPlaylistsCount(count),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: sl<IPlaylistRepository>()
                    .streamMyActivePlaylists(_username!),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(context.l10n.noPlaylistsFound,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 16)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) =>
                        _playlistCard(snapshot.data!.docs[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MusicSwipeFooter(
        activeIndex: 2,
        onHeart: () {},
        onChat: () {},
        onAdd: () {},
        onTrophy: () {},
        onVolume: () {},
      ),
    );
  }

  Widget _playlistCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final imageUrl = data['imageUrl'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.2), width: 2),
        color: Colors.white.withValues(alpha: 0.08),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: GestureDetector(
                    onTap: () => _pickAndUploadImage(doc.id),
                    child: CachedImage(
                      imageUrl: imageUrl,
                      width: 70,
                      height: 70,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] ?? context.l10n.defaultUntitled,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      Text(data['platform'] ?? context.l10n.defaultUnknown,
                          style:
                              const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.amber),
                  onPressed: () => _showEditDialog(doc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete,
                      color: Colors.redAccent),
                  onPressed: () => _confirmDelete(doc),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.pinkAccent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '${data["saves"] ?? 0} ${context.l10n.labelSaves}',
                style: const TextStyle(
                    color: Colors.pinkAccent,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            if (data['genres'] != null)
              Text(
                '${context.l10n.genresLabel}: ${(data["genres"] as List).join(", ")}',
                style: const TextStyle(color: Colors.white70),
              ),
            if (data['songExchange'] == true &&
                data['exchangeGenres'] != null)
              Text(
                '${context.l10n.exchangeLabel}: ${(data["exchangeGenres"] as List).join(", ")}',
                style: const TextStyle(color: Colors.white70),
              ),
            if (data['description'] != null &&
                (data['description'] as String).isNotEmpty)
              Text(
                '${context.l10n.descriptionFieldLabel}: ${data["description"]}',
                style: const TextStyle(color: Colors.white70),
              ),
            const SizedBox(height: 8),
            Text(
              '${context.l10n.createdLabel}: ${data["createdAt"]?.toDate().toString().split(" ").first ?? ""}',
              style: const TextStyle(
                  color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.confirmDeleteTitle),
        content: Text(context.l10n.confirmDeletePlaylistMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.l10n.changeEmailCancel)),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await sl<IPlaylistRepository>().deletePlaylist(doc.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text(context.l10n.playlistDeletedSuccess)));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          context.l10n.deleteErrorMessage(e.toString())),
                      backgroundColor: Colors.red));
                }
              }
            },
            child: Text(context.l10n.deleteAccountDelete,
                style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    final data = doc.data();
    final titleCtrl =
        TextEditingController(text: data['title'] ?? '');
    final descCtrl =
        TextEditingController(text: data['description'] ?? '');
    final savesCtrl = TextEditingController(
        text: (data['saves'] ?? 0).toString());

    final genres =
        await ref.read(genresProvider.future).catchError((_) => <String>[]);
    final platforms = await ref
        .read(streamingPlatformsProvider.future)
        .catchError((_) => <String>[]);

    if (!mounted) return;
    final l10n = context.l10n;

    String selectedPlatform = data['platform'] ?? '';
    List<String> existing = List<String>.from(data['genres'] ?? []);
    String? g1 = existing.isNotEmpty ? existing[0] : null;
    String? g2 = existing.length > 1 ? existing[1] : null;
    String? g3 = existing.length > 2 ? existing[2] : null;
    bool songExchange = data['songExchange'] ?? false;
    List<String> exEx =
        List<String>.from(data['exchangeGenres'] ?? []);
    String? e1 = exEx.isNotEmpty ? exEx[0] : null;
    String? e2 = exEx.length > 1 ? exEx[1] : null;
    String? e3 = exEx.length > 2 ? exEx[2] : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(l10n.editPlaylistTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: titleCtrl,
                    decoration:
                        InputDecoration(labelText: l10n.titleFieldLabel)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedPlatform.isNotEmpty
                      ? selectedPlatform
                      : null,
                  items: platforms
                      .map((p) =>
                          DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) =>
                      setS(() => selectedPlatform = v ?? ''),
                  decoration: InputDecoration(
                      labelText: l10n.filterPlatformLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                    controller: savesCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: l10n.savesCountLabel),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ]),
                const SizedBox(height: 12),
                ...[
                  [g1, l10n.genre1Label, l10n.genre1SelectHint],
                  [g2, l10n.genre2Label, l10n.genre2SelectHint],
                  [g3, l10n.genre3Label, l10n.genre3SelectHint],
                ].asMap().entries.map((entry) {
                  final idx = entry.key;
                  final row = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: DropdownButtonFormField<String>(
                      initialValue: row[0],
                      hint: Text(row[2] as String),
                      items: genres
                          .map((g) => DropdownMenuItem(
                              value: g, child: Text(g)))
                          .toList(),
                      onChanged: (v) => setS(() {
                        if (idx == 0) g1 = v;
                        if (idx == 1) g2 = v;
                        if (idx == 2) g3 = v;
                      }),
                      decoration: InputDecoration(
                          labelText: row[1] as String),
                    ),
                  );
                }),
                CheckboxListTile(
                  value: songExchange,
                  onChanged: (v) =>
                      setS(() => songExchange = v ?? false),
                  title: Text(l10n.exchangeInterestLabel),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                if (songExchange) ...[
                  ...[
                    [e1, l10n.exchangeGenre1Label],
                    [e2, l10n.exchangeGenre2Label],
                    [e3, l10n.exchangeGenre3Label],
                  ].asMap().entries.map((entry) {
                    final idx = entry.key;
                    final row = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DropdownButtonFormField<String>(
                        initialValue: row[0],
                        items: genres
                            .map((g) => DropdownMenuItem(
                                value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) => setS(() {
                          if (idx == 0) e1 = v;
                          if (idx == 1) e2 = v;
                          if (idx == 2) e3 = v;
                        }),
                        decoration: InputDecoration(
                            labelText: row[1] as String),
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 12),
                TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                        labelText: l10n.descriptionFieldLabel)),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.changeEmailCancel)),
            ElevatedButton(
              onPressed: () async {
                final savesVal =
                    int.tryParse(savesCtrl.text.trim());
                if (savesVal == null || savesVal < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(l10n.invalidNumberError)));
                  return;
                }
                final update = {
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'platform': selectedPlatform,
                  'saves': savesVal,
                  'isActive': true,
                  'genres': [
                    if (g1 != null) g1!,
                    if (g2 != null) g2!,
                    if (g3 != null) g3!,
                  ],
                  'songExchange': songExchange,
                  'updatedAt': FieldValue.serverTimestamp(),
                };
                if (songExchange) {
                  update['exchangeGenres'] = [
                    if (e1 != null) e1!,
                    if (e2 != null) e2!,
                    if (e3 != null) e3!,
                  ];
                } else {
                  update['exchangeGenres'] = FieldValue.delete();
                }
                await sl<IPlaylistRepository>()
                    .updatePlaylist(doc.id, update);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(l10n.playlistUpdatedSuccess)));
                }
              },
              child: Text(l10n.saveButton),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(String docId) async {
    final l10n = context.l10n;
    try {
      Uint8List? bytes;
      String? name;

      if (kIsWeb) {
        final result = await FilePicker.platform
            .pickFiles(type: FileType.image, withData: true);
        if (result != null && result.files.single.bytes != null) {
          bytes = result.files.single.bytes!;
          name = result.files.single.name;
        }
      } else {
        final picked =
            await ImagePicker().pickImage(source: ImageSource.gallery);
        if (picked != null) {
          bytes = await File(picked.path).readAsBytes();
          name = picked.name;
        }
      }

      if (bytes == null || name == null) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.errorSomethingWrong),
              content: Text(l10n.noImageSelectedError),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.ok))
              ],
            ),
          );
        }
        return;
      }

      final url = await sl<IPlaylistRepository>().uploadPlaylistImage(
        bytes: bytes,
        fileName: name,
      );

      if (url != null && url.isNotEmpty) {
        await sl<IPlaylistRepository>().updatePlaylist(docId, {'imageUrl': url});
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.uploadSuccessTitle),
              content: Text(l10n.uploadSuccessMessage),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.ok))
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.errorSomethingWrong),
            content: Text(l10n.uploadFailedError(e.toString())),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.ok))
            ],
          ),
        );
      }
    }
  }
}
