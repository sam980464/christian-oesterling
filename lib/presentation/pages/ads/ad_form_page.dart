import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../domain/entities/ad_entity.dart';
import '../../../domain/repositories/i_ad_repository.dart';
import '../../../domain/repositories/i_auth_repository.dart';

class AdFormPage extends StatefulWidget {
  const AdFormPage({super.key});

  @override
  State<AdFormPage> createState() => _AdFormPageState();
}

class _AdFormPageState extends State<AdFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();

  Uint8List? _pickedImageBytes;
  AdLocation _selectedLocation = AdLocation.musicSwipe1;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  // Banner target dimensions (matches AdBannerWidget defaults)
  static const int _bannerWidth = 640;
  static const int _bannerHeight = 72;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    // Decode image to read actual pixel dimensions
    final bytes = await picked.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final width = frame.image.width;
    final height = frame.image.height;
    frame.image.dispose();
    codec.dispose();

    // Validate aspect ratio within ±20% of 640×72
    const expected = _bannerWidth / _bannerHeight;
    final actual = width / height;
    if ((actual - expected).abs() > expected * 0.2) {
      if (mounted) {
        setState(() => _error = context.l10n.adImageDimensionError(
              _bannerWidth,
              _bannerHeight,
              expected.toStringAsFixed(1),
              width,
              height,
            ));
      }
      return;
    }

    setState(() {
      _pickedImageBytes = bytes;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uid = sl<IAuthRepository>().currentUser?.uid ?? '';
      await sl<IAdRepository>().saveAd(
        title: _titleController.text.trim(),
        imageBytes: _pickedImageBytes,
        location: _selectedLocation,
        createdBy: uid,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.advertisementPublished)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst(RegExp(r'^.*Exception: '), '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.createAdvertisement,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade200, height: 1),
        ),
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title ────────────────────────────────────────────
              const Text('Title',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration('Enter advertisement title'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Title is required' : null,
              ),

              const SizedBox(height: 20),

              // ── Image ────────────────────────────────────────────
              const Text('Image (optional)',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _pickedImageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(_pickedImageBytes!, fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                size: 40, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text('Tap to select image',
                                style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 13)),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Location ─────────────────────────────────────────
              const Text('Location',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 4),
              const Text(
                'Where should this ad appear in the app?',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<AdLocation>(
                initialValue: _selectedLocation,
                decoration: _inputDecoration('Select banner slot'),
                isExpanded: true,
                items: _buildLocationItems(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedLocation = v);
                },
              ),

              const SizedBox(height: 12),

              // Location description
              _LocationHint(location: _selectedLocation),

              const SizedBox(height: 24),

              // ── Error ─────────────────────────────────────────────
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red, fontSize: 13)),
                ),
                const SizedBox(height: 16),
              ],

              // ── Submit ────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(context.l10n.publishAdvertisement,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<AdLocation>> _buildLocationItems() {
    // Each group: (page label, icon, list of slot values)
    const groups = [
      (
        'Music Swipe',
        Icons.music_note_outlined,
        [AdLocation.musicSwipe1, AdLocation.musicSwipe2, AdLocation.musicSwipe3],
      ),
      (
        'Add Content',
        Icons.add_circle_outline,
        [AdLocation.addContent1, AdLocation.addContent2, AdLocation.addContent3],
      ),
      (
        'Chat Pages',
        Icons.chat_bubble_outline,
        [AdLocation.chat],
      ),
    ];

    const slotLabel = {
      AdLocation.musicSwipe1: 'Banner 1 – top of page',
      AdLocation.musicSwipe2: 'Banner 2 – above Influencer section',
      AdLocation.musicSwipe3: 'Banner 3 – above Songs section',
      AdLocation.addContent1: 'Banner 1 – top of page',
      AdLocation.addContent2: 'Banner 2 – above Influencer section',
      AdLocation.addContent3: 'Banner 3 – above Songs section',
      AdLocation.chat: 'Inline (every 4th message)',
    };

    final items = <DropdownMenuItem<AdLocation>>[];
    for (final (page, icon, slots) in groups) {
      // Section header (not selectable)
      items.add(DropdownMenuItem<AdLocation>(
        enabled: false,
        value: null,
        child: Row(
          children: [
            Icon(icon, size: 14, color: const Color(0xFF2563EB)),
            const SizedBox(width: 6),
            Text(
              page,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2563EB),
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ));
      // Slot items
      for (final loc in slots) {
        items.add(DropdownMenuItem<AdLocation>(
          value: loc,
          child: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(
              slotLabel[loc] ?? AdEntity.locationLabel(loc),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ));
      }
    }
    return items;
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}

// ─── Location hint ────────────────────────────────────────────────────────────

class _LocationHint extends StatelessWidget {
  final AdLocation location;
  const _LocationHint({required this.location});

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (location) {
      AdLocation.musicSwipe1 => (
          Icons.music_note_outlined,
          'Music Swipe – Banner 1 at the top of the page'
        ),
      AdLocation.musicSwipe2 => (
          Icons.music_note_outlined,
          'Music Swipe – Banner 2 above the Influencer section'
        ),
      AdLocation.musicSwipe3 => (
          Icons.music_note_outlined,
          'Music Swipe – Banner 3 above the Songs section'
        ),
      AdLocation.addContent1 => (
          Icons.add_circle_outline,
          'Add Content – Banner 1 at the top of the page'
        ),
      AdLocation.addContent2 => (
          Icons.add_circle_outline,
          'Add Content – Banner 2 above the Influencer section'
        ),
      AdLocation.addContent3 => (
          Icons.add_circle_outline,
          'Add Content – Banner 3 above the Songs section'
        ),
      AdLocation.chat => (
          Icons.chat_bubble_outline,
          'Chat Pages – shown inline after every 4th message'
        ),
      AdLocation.all => (
          Icons.public,
          'All Pages – shown on every banner slot in the app'
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF2563EB)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Color(0xFF1D4ED8), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
