import 'dart:ui';
import 'dart:io' show File;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';
import 'package:music_swap/core/extensions/responsive_extension.dart';
import 'package:music_swap/core/theme/app_gradients.dart';
import 'package:music_swap/core/widgets/common/buttons/custom_back_button.dart';
import 'package:music_swap/core/widgets/common/buttons/submit_button.dart';
import 'package:music_swap/widgets/app_footer_widget.dart';
import 'package:music_swap/widgets/app_header_widget.dart';

import '../../../core/di/service_locator.dart';
import '../../../domain/repositories/i_auth_repository.dart';
import '../../../domain/repositories/i_music_repository.dart';
import '../../../domain/repositories/i_playlist_repository.dart';
import '../../../presentation/viewmodels/music_viewmodel.dart';

class CreatePlaylistPage extends ConsumerStatefulWidget {
  const CreatePlaylistPage({super.key});

  @override
  ConsumerState<CreatePlaylistPage> createState() =>
      _CreatePlaylistPageState();
}

class _CreatePlaylistPageState extends ConsumerState<CreatePlaylistPage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  File? _selectedImageFile;
  Uint8List? _selectedImageBytes;
  String? _selectedFileName;
  bool _isSubmitting = false;
  bool _loading = true;

  final _platformNotifier = ValueNotifier<String?>(null);
  final _genre1 = ValueNotifier<String?>(null);
  final _genre2 = ValueNotifier<String?>(null);
  final _genre3 = ValueNotifier<String?>(null);
  final _exGenre1 = ValueNotifier<String?>(null);
  final _exGenre2 = ValueNotifier<String?>(null);
  final _exGenre3 = ValueNotifier<String?>(null);
  final _songExchange = ValueNotifier<bool>(false);

  final _titleCtrl = TextEditingController();
  final _savesCtrl = TextEditingController(text: '1');
  final _linkCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await sl<IAuthRepository>().getUsername();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _platformNotifier.dispose();
    _genre1.dispose();
    _genre2.dispose();
    _genre3.dispose();
    _exGenre1.dispose();
    _exGenre2.dispose();
    _exGenre3.dispose();
    _songExchange.dispose();
    _titleCtrl.dispose();
    _savesCtrl.dispose();
    _linkCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    const maxBytes = 10 * 1024 * 1024;
    Uint8List? bytes;
    String? name;

    if (kIsWeb) {
      final result = await FilePicker.platform
          .pickFiles(type: FileType.image, withData: true);
      if (result != null && result.files.single.bytes != null) {
        bytes = result.files.single.bytes!;
        name = result.files.single.name;
        if (bytes.length > maxBytes) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.imageTooLargeError)));
          }
          return;
        }
      }
    } else {
      final picked =
          await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final file = File(picked.path);
        if (await file.length() > maxBytes) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.imageTooLargeError)));
          }
          return;
        }
        bytes = await file.readAsBytes();
        name = picked.name;
        if (mounted) setState(() => _selectedImageFile = file);
      }
    }

    if (bytes != null && name != null) {
      setState(() {
        _selectedImageBytes = bytes;
        _selectedFileName = name;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final l10n = context.l10n;

    try {
      final authRepo = sl<IAuthRepository>();
      final playlistRepo = sl<IPlaylistRepository>();

      final user = authRepo.currentUser;
      String createdBy = 'Guest';
      if (user != null) {
        final userData = await authRepo.getUserData(user.uid);
        createdBy = userData?['username'] ?? user.email ?? 'Guest';
      }

      String? imageUrl;
      if (_selectedImageBytes != null || _selectedImageFile != null) {
        final fileName = _selectedFileName ?? 'upload.png';
        final fileBytes = kIsWeb
            ? _selectedImageBytes!
            : await _selectedImageFile!.readAsBytes();
        imageUrl = await playlistRepo.uploadPlaylistImage(
          bytes: fileBytes,
          fileName: fileName,
        );
      }

      await playlistRepo.createPlaylist({
        'title': _titleCtrl.text.trim(),
        'platform': _platformNotifier.value,
        'saves': int.tryParse(_savesCtrl.text.trim()) ?? 1,
        'link': _linkCtrl.text.trim(),
        'isActive': true,
        'genres': [_genre1.value, _genre2.value, _genre3.value]
          ..removeWhere((g) => g == null),
        'songExchange': _songExchange.value,
        if (_songExchange.value)
          'exchangeGenres': [
            _exGenre1.value,
            _exGenre2.value,
            _exGenre3.value,
          ]..removeWhere((g) => g == null),
        'description': _descCtrl.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': createdBy,
        'imageUrl': imageUrl,
      });

      if (!mounted) return;
      context.go('/welcome');
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.playlistSavedSuccess)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveErrorMessage(e.toString()))));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    final genresAsync = ref.watch(genresProvider);
    final platformsAsync = ref.watch(streamingPlatformsProvider);
    final genres = genresAsync.value ?? [];
    final platforms = platformsAsync.value ?? [];
    final musicRepo = sl<IMusicRepository>();

    return Scaffold(
      body: Column(
        children: [
          const AppHeader(version: 'V1.0'),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.pageBackground,
              ),
              child: Column(
                children: [
                  CustomBackButton(label: context.l10n.backToHome),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                                sigmaX: 15, sigmaY: 15),
                            child: Container(
                              width: context.contentMaxWidth,
                              margin: const EdgeInsets.all(24),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withValues(alpha: 0.05),
                                borderRadius:
                                    BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white
                                      .withValues(alpha: 0.7),
                                  width: 1.5,
                                ),
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l10n
                                          .createPlaylistPageTitle,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                                    const SizedBox(height: 16),
                                    InkWell(
                                      onTap: _pickImage,
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      child: Container(
                                        height: 150,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.05),
                                          borderRadius:
                                              BorderRadius.circular(
                                                  12),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: _buildImagePreview(),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    _textField(
                                      context.l10n
                                          .playlistTitleFieldLabel,
                                      controller: _titleCtrl,
                                    ),
                                    const SizedBox(height: 20),
                                    ValueListenableBuilder<String?>(
                                      valueListenable: _platformNotifier,
                                      builder: (context, value, _) =>
                                          DropdownButtonFormField<
                                              String>(
                                        initialValue: value,
                                        decoration: _dropDecoration(
                                            context.l10n
                                                .streamingPlatformLabel),
                                        dropdownColor: Colors.black87,
                                        style: const TextStyle(
                                            color: Colors.white),
                                        items: platforms
                                            .map((p) => DropdownMenuItem(
                                                value: p,
                                                child: Text(p)))
                                            .toList(),
                                        onChanged: (v) =>
                                            _platformNotifier.value =
                                                v,
                                        validator: (v) => v == null
                                            ? context.l10n
                                                .selectPlatformError
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: _savesCtrl,
                                            keyboardType:
                                                TextInputType.number,
                                            decoration: _dropDecoration(
                                                context.l10n
                                                    .savesCountRequiredLabel),
                                            style: const TextStyle(
                                                color: Colors.white),
                                            validator: (v) {
                                              if (v == null ||
                                                  v.isEmpty) {
                                                return context.l10n
                                                    .requiredFieldError;
                                              }
                                              final n =
                                                  int.tryParse(v);
                                              if (n == null || n < 1) {
                                                return context.l10n
                                                    .minimumOneError;
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.arrow_drop_up,
                                                  color: Colors.white),
                                              onPressed: () {
                                                final n = int.tryParse(
                                                        _savesCtrl
                                                            .text) ??
                                                    0;
                                                setState(() =>
                                                    _savesCtrl.text =
                                                        (n + 1)
                                                            .toString());
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                  Icons
                                                      .arrow_drop_down,
                                                  color: Colors.white),
                                              onPressed: () {
                                                final n = int.tryParse(
                                                        _savesCtrl
                                                            .text) ??
                                                    1;
                                                if (n > 1) {
                                                  setState(() =>
                                                      _savesCtrl.text =
                                                          (n - 1)
                                                              .toString());
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    _textField(
                                      context.l10n
                                          .playlistLinkOptionalLabel,
                                      controller: _linkCtrl,
                                      keyboard: TextInputType.url,
                                      validator: (v) =>
                                          musicRepo.validateUrl(v,
                                              isRequired: false),
                                    ),
                                    const SizedBox(height: 20),
                                    _genreDropdown(
                                        context.l10n.genre1Label,
                                        _genre1,
                                        genres,
                                        musicRepo),
                                    const SizedBox(height: 12),
                                    _genreDropdown(
                                        context.l10n.genre2Label,
                                        _genre2,
                                        genres,
                                        musicRepo),
                                    const SizedBox(height: 12),
                                    _genreDropdown(
                                        context.l10n.genre3Label,
                                        _genre3,
                                        genres,
                                        musicRepo),
                                    ValueListenableBuilder<bool>(
                                      valueListenable: _songExchange,
                                      builder: (context, value, _) =>
                                          CheckboxListTile(
                                        value: value,
                                        onChanged: (v) {
                                          _songExchange.value =
                                              v ?? false;
                                          if (!_songExchange.value) {
                                            _exGenre1.value = null;
                                            _exGenre2.value = null;
                                            _exGenre3.value = null;
                                          }
                                        },
                                        title: Text(
                                          context.l10n
                                              .exchangeInterestLabel,
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                        controlAffinity:
                                            ListTileControlAffinity
                                                .leading,
                                        activeColor: Colors.blueAccent,
                                        checkColor: Colors.white,
                                      ),
                                    ),
                                    ValueListenableBuilder<bool>(
                                      valueListenable: _songExchange,
                                      builder: (context, enabled, _) {
                                        if (!enabled) {
                                          return const SizedBox
                                              .shrink();
                                        }
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 20),
                                            Text(
                                              context.l10n
                                                  .exchangeGenresSectionTitle,
                                              style: const TextStyle(
                                                  color:
                                                      Colors.white70),
                                            ),
                                            const SizedBox(height: 10),
                                            _exGenreDropdown(
                                                context.l10n
                                                    .exchangeGenre1SelectHint,
                                                _exGenre1,
                                                genres,
                                                musicRepo,
                                                required: true),
                                            const SizedBox(height: 12),
                                            _exGenreDropdown(
                                                context.l10n
                                                    .exchangeGenre2SelectHint,
                                                _exGenre2,
                                                genres,
                                                musicRepo,
                                                required: false),
                                            const SizedBox(height: 12),
                                            _exGenreDropdown(
                                                context.l10n
                                                    .exchangeGenre3SelectHint,
                                                _exGenre3,
                                                genres,
                                                musicRepo,
                                                required: false),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 20),
                                    _textField(
                                      context.l10n.descriptionFieldLabel,
                                      controller: _descCtrl,
                                      keyboard: TextInputType.multiline,
                                    ),
                                    const SizedBox(height: 24),
                                    SubmitButton(
                                      label: context.l10n.filterDone,
                                      isLoading: _isSubmitting,
                                      onPressed: _submitForm,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MusicSwipeFooter(activeIndex: 2),
    );
  }

  Widget _buildImagePreview() {
    if (kIsWeb && _selectedImageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover),
      );
    }
    if (!kIsWeb && _selectedImageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(_selectedImageFile!, fit: BoxFit.cover),
      );
    }
    return Center(
      child: Text(context.l10n.uploadImageLabel,
          style: const TextStyle(color: Colors.white70)),
    );
  }

  Widget _genreDropdown(String label, ValueNotifier<String?> notifier,
      List<String> genres, IMusicRepository repo) {
    return ValueListenableBuilder<String?>(
      valueListenable: notifier,
      builder: (context, value, _) => DropdownButtonFormField<String>(
        initialValue: value,
        decoration: _dropDecoration(label),
        dropdownColor: Colors.black87,
        style: const TextStyle(color: Colors.white),
        items: repo
            .getFilteredGenres(
                allGenres: genres,
                selectedGenres: [
                  _genre1.value,
                  _genre2.value,
                  _genre3.value
                ],
                currentValue: value)
            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
            .toList(),
        onChanged: (v) => notifier.value = v,
        validator: (v) =>
            label.contains('*') && (v == null || v.isEmpty)
                ? context.l10n.selectGenreError
                : null,
      ),
    );
  }

  Widget _exGenreDropdown(String label, ValueNotifier<String?> notifier,
      List<String> genres, IMusicRepository repo,
      {required bool required}) {
    return ValueListenableBuilder<String?>(
      valueListenable: notifier,
      builder: (context, value, _) => DropdownButtonFormField<String>(
        initialValue: value,
        decoration: _dropDecoration(label),
        dropdownColor: Colors.black87,
        style: const TextStyle(color: Colors.white),
        items: repo
            .getFilteredGenres(
                allGenres: genres,
                selectedGenres: [
                  _exGenre1.value,
                  _exGenre2.value,
                  _exGenre3.value
                ],
                currentValue: value)
            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
            .toList(),
        onChanged: (v) => notifier.value = v,
        validator: (v) =>
            _songExchange.value && required && (v == null || v.isEmpty)
                ? context.l10n.selectGenreError
                : null,
      ),
    );
  }

  Widget _textField(String label,
      {TextEditingController? controller,
      TextInputType keyboard = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: _dropDecoration(label),
      style: const TextStyle(color: Colors.white),
      validator: validator ??
          (v) => label.contains('*') && (v == null || v.isEmpty)
              ? context.l10n.requiredFieldError
              : null,
    );
  }

  InputDecoration _dropDecoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        ),
        labelStyle: const TextStyle(color: Colors.white70),
      );
}
