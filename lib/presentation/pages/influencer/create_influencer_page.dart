import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:typed_data';
import 'dart:io' show File;
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/utils/platform_utils.dart';
import '../../../core/utils/virtual_keyboard_overlay.dart';
import '../../../core/widgets/common/buttons/custom_back_button.dart';
import '../../../core/widgets/common/buttons/submit_button.dart';
import '../../../core/widgets/common/custom_dropdown_widget.dart';
import '../../../core/widgets/common/custom_genre_dropdown_widget.dart';
import '../../../domain/repositories/i_auth_repository.dart';
import '../../../domain/repositories/i_influencer_repository.dart';
import '../../../presentation/viewmodels/music_viewmodel.dart';
import '../../../widgets/app_header_widget.dart';
import '../../../widgets/app_footer_widget.dart';

class CreateInfluencerPage extends ConsumerStatefulWidget {
  const CreateInfluencerPage({super.key});

  @override
  ConsumerState<CreateInfluencerPage> createState() =>
      _CreateInfluencerPageState();
}

class _CreateInfluencerPageState extends ConsumerState<CreateInfluencerPage> {
  bool _isEditing = false;
  bool _isSubmitting = false;

  File? _selectedImageFile;
  Uint8List? _selectedImageBytes;
  String? _selectedFileName;
  final ImagePicker _picker = ImagePicker();

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _followersController = TextEditingController(
    text: '1',
  );
  final TextEditingController _bioController = TextEditingController();

  final _selectedPlatform = ValueNotifier<String?>(null);
  final _genre1 = ValueNotifier<String?>(null);
  final _genre2 = ValueNotifier<String?>(null);
  final _genre3 = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChange);
    _selectedPlatform.dispose();
    _genre1.dispose();
    _genre2.dispose();
    _genre3.dispose();
    _titleController.dispose();
    _followersController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    final focusNode = FocusManager.instance.primaryFocus;
    final bool isTextInputFocused =
        focusNode != null &&
        focusNode.context != null &&
        focusNode.context!.widget is EditableText;
    if (_isEditing != isTextInputFocused) {
      setState(() => _isEditing = isTextInputFocused);
    }
  }

  Future<void> _pickImage() async {
    const maxSize = 10 * 1024 * 1024;
    final tooLargeMsg = context.l10n.imageTooLargeError;

    if (kIsWeb) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result != null && result.files.single.bytes != null) {
        if (result.files.single.bytes!.length > maxSize) {
          _showSnack(tooLargeMsg);
          return;
        }
        setState(() {
          _selectedImageBytes = result.files.single.bytes!;
          _selectedFileName = result.files.single.name;
        });
      }
    } else {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final file = File(picked.path);
        if (await file.length() > maxSize) {
          _showSnack(tooLargeMsg);
          return;
        }
        setState(() {
          _selectedImageFile = file;
          _selectedFileName = picked.name;
        });
      }
    }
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
      child: Text(
        context.l10n.uploadInfluencerImageLabel,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final l10n = context.l10n;
    final authRepo = sl<IAuthRepository>();
    final influencerRepo = sl<IInfluencerRepository>();

    try {
      final user = authRepo.currentUser;
      String createdBy = 'Guest';
      if (user != null) {
        createdBy = await authRepo.getUsername();
      }

      String? imageUrl;
      if ((kIsWeb && _selectedImageBytes != null) ||
          (!kIsWeb && _selectedImageFile != null)) {
        final bytes = kIsWeb
            ? _selectedImageBytes!
            : await _selectedImageFile!.readAsBytes();
        imageUrl = await influencerRepo.uploadInfluencerImage(
          bytes: bytes,
          fileName: _selectedFileName ?? 'influencer.png',
        );
      }

      final genres = [
        _genre1.value,
        _genre2.value,
        _genre3.value,
      ].whereType<String>().toList();

      await influencerRepo.createInfluencer(
        title: _titleController.text.trim(),
        platform: _selectedPlatform.value!,
        genres: genres,
        followers: int.parse(_followersController.text),
        biography: _bioController.text.trim(),
        createdBy: createdBy,
        imageUrl: imageUrl,
      );

      _showSnack(l10n.influencerSavedSuccess);

      _formKey.currentState?.reset();
      _titleController.clear();
      _followersController.text = '1';
      _selectedPlatform.value = null;
      _genre1.value = null;
      _genre2.value = null;
      _genre3.value = null;
      _selectedImageFile = null;
      _selectedImageBytes = null;
      _selectedFileName = null;

      if (!mounted) return;
      context.go('/welcome');
    } catch (e) {
      _showSnack(l10n.influencerSaveError(e.toString()));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final platformsAsync = ref.watch(socialPlatformsProvider);
    final genresAsync = ref.watch(genresProvider);

    final platforms = platformsAsync.maybeWhen(
      data: (list) => list,
      orElse: () => <String>[],
    );
    final genres = genresAsync.maybeWhen(
      data: (list) => list,
      orElse: () => <String>[],
    );

    final bool isLoading =
        platformsAsync.isLoading || genresAsync.isLoading;

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool showFooter = kIsWeb && context.isMobile && !_isEditing;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          if (PlatformUtils.useVirtualKeyboard) {
            VirtualKeyboardOverlay.close();
          }
        },
        child: Stack(
          children: [
            Column(
              children: [
                AppHeader(version: 'V1.0'),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFE93A7D),
                          Color(0xFF6C63FF),
                          Color(0xFF2196F3),
                          Color(0xFF26A69A),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        CustomBackButton(label: context.l10n.backToHome),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.only(
                                bottom: showFooter ? 100 : 24,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 15,
                                    sigmaY: 15,
                                  ),
                                  child: Container(
                                    width: context.contentMaxWidth,
                                    padding: const EdgeInsets.all(20),
                                    margin: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    child: Form(
                                      key: _formKey,
                                      autovalidateMode:
                                          AutovalidateMode.onUserInteraction,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            context.l10n.addInfluencerTitle,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 20),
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
                                                    BorderRadius.circular(12),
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
                                            context.l10n.influencerTitleLabel,
                                            controller: _titleController,
                                          ),
                                          const SizedBox(height: 20),
                                          ValueListenableBuilder<String?>(
                                            valueListenable: _selectedPlatform,
                                            builder: (context, value, _) {
                                              return CustomDropdownField<
                                                String>(
                                                label: context.l10n
                                                    .socialMediaPlatformLabel,
                                                value: value,
                                                hintText: context.l10n
                                                    .socialMediaPlatformLabel,
                                                isRequired: true,
                                                items: platforms
                                                    .map(
                                                      (e) => DropdownMenuItem(
                                                        value: e,
                                                        child: Text(e),
                                                      ),
                                                    )
                                                    .toList(),
                                                onChanged: (val) =>
                                                    _selectedPlatform.value =
                                                        val,
                                              );
                                            },
                                          ),
                                          const SizedBox(height: 20),
                                          ValueListenableBuilder<String?>(
                                            valueListenable: _genre1,
                                            builder: (context, g1, _) =>
                                                ValueListenableBuilder<String?>(
                                                  valueListenable: _genre2,
                                                  builder: (context, g2, _) =>
                                                      ValueListenableBuilder<
                                                        String?
                                                      >(
                                                        valueListenable:
                                                            _genre3,
                                                        builder: (
                                                          context,
                                                          g3,
                                                          _,
                                                        ) =>
                                                            CustomGenreDropdown(
                                                              label: context
                                                                  .l10n
                                                                  .genre1SelectHint,
                                                              index: 1,
                                                              allGenres:
                                                                  genres,
                                                              selectedGenres: [
                                                                g1,
                                                                g2,
                                                                g3,
                                                              ],
                                                              currentValue: g1,
                                                              isRequired:
                                                                  false,
                                                              onChanged: (val) =>
                                                                  _genre1
                                                                      .value =
                                                                      val,
                                                            ),
                                                      ),
                                                ),
                                          ),
                                          const SizedBox(height: 12),
                                          ValueListenableBuilder<String?>(
                                            valueListenable: _genre1,
                                            builder: (context, g1, _) =>
                                                ValueListenableBuilder<String?>(
                                                  valueListenable: _genre2,
                                                  builder: (context, g2, _) =>
                                                      ValueListenableBuilder<
                                                        String?
                                                      >(
                                                        valueListenable:
                                                            _genre3,
                                                        builder: (
                                                          context,
                                                          g3,
                                                          _,
                                                        ) =>
                                                            CustomGenreDropdown(
                                                              label: context
                                                                  .l10n
                                                                  .genre2SelectHint,
                                                              index: 2,
                                                              allGenres:
                                                                  genres,
                                                              selectedGenres: [
                                                                g1,
                                                                g2,
                                                                g3,
                                                              ],
                                                              currentValue: g2,
                                                              isRequired:
                                                                  false,
                                                              onChanged: (val) =>
                                                                  _genre2
                                                                      .value =
                                                                      val,
                                                            ),
                                                      ),
                                                ),
                                          ),
                                          const SizedBox(height: 12),
                                          ValueListenableBuilder<String?>(
                                            valueListenable: _genre1,
                                            builder: (context, g1, _) =>
                                                ValueListenableBuilder<String?>(
                                                  valueListenable: _genre2,
                                                  builder: (context, g2, _) =>
                                                      ValueListenableBuilder<
                                                        String?
                                                      >(
                                                        valueListenable:
                                                            _genre3,
                                                        builder: (
                                                          context,
                                                          g3,
                                                          _,
                                                        ) =>
                                                            CustomGenreDropdown(
                                                              label: context
                                                                  .l10n
                                                                  .genre3SelectHint,
                                                              index: 3,
                                                              allGenres:
                                                                  genres,
                                                              selectedGenres: [
                                                                g1,
                                                                g2,
                                                                g3,
                                                              ],
                                                              currentValue: g3,
                                                              isRequired:
                                                                  false,
                                                              onChanged: (val) =>
                                                                  _genre3
                                                                      .value =
                                                                      val,
                                                            ),
                                                      ),
                                                ),
                                          ),
                                          const SizedBox(height: 20),
                                          _textField(
                                            context.l10n.followersRequiredLabel,
                                            controller: _followersController,
                                          ),
                                          const SizedBox(height: 20),
                                          _textField(
                                            context.l10n.biographyOptionalLabel,
                                            controller: _bioController,
                                            minLines: 3,
                                            maxLines: 5,
                                          ),
                                          const SizedBox(height: 30),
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
          ],
        ),
      ),
      bottomNavigationBar: MusicSwipeFooter(activeIndex: 2),
    );
  }

  Widget _textField(
    String label, {
    TextEditingController? controller,
    TextInputType keyboard = TextInputType.text,
    int? minLines,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      minLines: minLines,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        floatingLabelStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      validator:
          validator ??
          (val) => (label.contains('*') && (val == null || val.isEmpty))
              ? context.l10n.requiredFieldError
              : null,
    );
  }
}
