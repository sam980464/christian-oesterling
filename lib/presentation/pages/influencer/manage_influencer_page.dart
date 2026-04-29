import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/extensions/snackbar_extension.dart';
import '../../../core/widgets/common/buttons/custom_back_button.dart';
import '../../../domain/repositories/i_auth_repository.dart';
import '../../../domain/repositories/i_influencer_repository.dart';
import '../../../presentation/viewmodels/music_viewmodel.dart';
import '../../../widgets/app_header_widget.dart';
import '../../../widgets/app_footer_widget.dart';
import '../../../widgets/media/cached_image.dart';

class ManageInfluencersPage extends ConsumerStatefulWidget {
  const ManageInfluencersPage({super.key});

  @override
  ConsumerState<ManageInfluencersPage> createState() =>
      _ManageInfluencersPageState();
}

class _ManageInfluencersPageState extends ConsumerState<ManageInfluencersPage> {
  String? _username;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final username = await sl<IAuthRepository>().getUsername();
    setState(() {
      _username = username;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.manageBackground,
        ),
        child: Column(
          children: [
            AppHeader(version: 'V1.0'),
            CustomBackButton(label: context.l10n.backToHome),

            // Header with count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: sl<IInfluencerRepository>()
                    .streamMyActiveInfluencers(_username!),
                builder: (context, snapshot) {
                  final count = snapshot.hasData ? snapshot.data!.size : 0;
                  return Text(
                    context.l10n.myInfluencersCount(count),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),

            // List
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: sl<IInfluencerRepository>()
                    .streamMyActiveInfluencers(_username!),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        context.l10n.noInfluencersFound,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (context, index) =>
                        _influencerCard(docs[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MusicSwipeFooter(activeIndex: 2),
    );
  }

  Widget _influencerCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final String biography = data['biography']?.toString() ?? '';
    final List<String> genreList =
        (data['genre'] is List)
            ? List<String>.from(
                (data['genre'] as List).map((e) => e.toString()),
              )
            : [];

    String createdDate = '';
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      createdDate = createdAt.toDate().toString().split(' ').first;
    }

    final imageUrl = data['imageUrl'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 2),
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
                SizedBox(
                  width: 70,
                  height: 70,
                  child: GestureDetector(
                    onTap: () => _pickAndUploadInfluencerImage(doc.id),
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
                        data['title']?.toString() ??
                            context.l10n.defaultUntitled,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        data['platform']?.toString() ?? '',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.amber),
                  onPressed: () => _showEditInfluencerDialog(doc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _deleteInfluencer(doc.id),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '${data['followers']?.toString() ?? '0'} ${context.l10n.labelFollowers}',
                style: const TextStyle(
                  color: Colors.blueAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (genreList.isNotEmpty)
              Text(
                '${context.l10n.filterGenreLabel}: ${genreList.join(', ')}',
                style: const TextStyle(color: Colors.white70),
              ),
            if (biography.isNotEmpty)
              Text(
                '${context.l10n.influencerBioLabel}: $biography',
                style: const TextStyle(color: Colors.white70),
              ),
            const SizedBox(height: 6),
            Text(
              '${context.l10n.createdLabel}: $createdDate',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadInfluencerImage(String docId) async {
    final influencerRepo = sl<IInfluencerRepository>();
    String? url;

    if (kIsWeb) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result != null && result.files.single.bytes != null) {
        url = await influencerRepo.uploadInfluencerImage(
          bytes: result.files.single.bytes!,
          fileName: result.files.single.name,
        );
      }
    } else {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await File(picked.path).readAsBytes();
        url = await influencerRepo.uploadInfluencerImage(
          bytes: bytes,
          fileName: picked.name,
        );
      }
    }

    if (url != null && url.isNotEmpty) {
      await influencerRepo.updateInfluencer(docId, {'imageUrl': url});
    }
  }

  Future<void> _showEditInfluencerDialog(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data();

    final platformsAsync = ref.read(socialPlatformsProvider);
    final genresAsync = ref.read(genresProvider);

    final platforms =
        (platformsAsync.valueOrNull ?? <String>[])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    final genres =
        (genresAsync.valueOrNull ?? <String>[])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    String? selectedPlatform = data['platform']?.toString().trim();
    if (selectedPlatform == null || !platforms.contains(selectedPlatform)) {
      selectedPlatform = null;
    }

    final existingGenres = List<String>.from(data['genre'] ?? []);
    String? selectedGenre1 =
        existingGenres.isNotEmpty && genres.contains(existingGenres[0])
            ? existingGenres[0]
            : null;
    String? selectedGenre2 =
        existingGenres.length > 1 && genres.contains(existingGenres[1])
            ? existingGenres[1]
            : null;
    String? selectedGenre3 =
        existingGenres.length > 2 && genres.contains(existingGenres[2])
            ? existingGenres[2]
            : null;

    final titleCtrl = TextEditingController(text: data['title'] ?? '');
    final followersCtrl = TextEditingController(
      text: (data['followers'] ?? 0).toString(),
    );
    final bioCtrl = TextEditingController(text: data['biography'] ?? '');

    if (!mounted) return;
    final l10n = context.l10n;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            title: Text(l10n.editInfluencerTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.titleFieldLabel,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: selectedPlatform,
                    items: platforms
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (val) =>
                        setModalState(() => selectedPlatform = val),
                    decoration: InputDecoration(
                      labelText: l10n.filterPlatformLabel,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: genres.contains(selectedGenre1)
                        ? selectedGenre1
                        : null,
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.genre1SelectHint),
                      ),
                      ...genres.map(
                        (g) => DropdownMenuItem(value: g, child: Text(g)),
                      ),
                    ],
                    onChanged: (val) =>
                        setModalState(() => selectedGenre1 = val),
                    decoration: InputDecoration(labelText: l10n.genre1Label),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: genres.contains(selectedGenre2)
                        ? selectedGenre2
                        : null,
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.genre2SelectHint),
                      ),
                      ...genres.map(
                        (g) => DropdownMenuItem(value: g, child: Text(g)),
                      ),
                    ],
                    onChanged: (val) =>
                        setModalState(() => selectedGenre2 = val),
                    decoration: InputDecoration(labelText: l10n.genre2Label),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: genres.contains(selectedGenre3)
                        ? selectedGenre3
                        : null,
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.genre3SelectHint),
                      ),
                      ...genres.map(
                        (g) => DropdownMenuItem(value: g, child: Text(g)),
                      ),
                    ],
                    onChanged: (val) =>
                        setModalState(() => selectedGenre3 = val),
                    decoration: InputDecoration(labelText: l10n.genre3Label),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: followersCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.labelFollowers),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bioCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.biographyHintLabel,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.changeEmailCancel),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final cleanedGenres = [
                      selectedGenre1,
                      selectedGenre2,
                      selectedGenre3,
                    ].whereType<String>().toList();

                    await sl<IInfluencerRepository>().updateInfluencer(
                      doc.id,
                      {
                        'title': titleCtrl.text.trim(),
                        'followers': int.tryParse(followersCtrl.text) ?? 0,
                        'biography': bioCtrl.text.trim(),
                        'platform': selectedPlatform ?? '',
                        'genre': cleanedGenres,
                        'isActive': true,
                        'updatedAt': FieldValue.serverTimestamp(),
                      },
                    );

                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    ctx.showSnackBar(l10n.influencerUpdatedSuccess);
                  } catch (e) {
                    debugPrint('Update error: $e');
                    if (ctx.mounted) {
                      ctx.showSnackBar(
                        l10n.influencerUpdateError,
                        backgroundColor: Colors.red,
                      );
                    }
                  }
                },
                child: Text(l10n.saveButton),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteInfluencer(String docId) async {
    await sl<IInfluencerRepository>().deleteInfluencer(docId);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.influencerDeletedSuccess)),
    );
  }
}
