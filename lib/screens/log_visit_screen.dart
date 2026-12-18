import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/visit.dart';
import '../state/visits_controller.dart';
import '../theme/app_theme.dart';
import '../theme/outcome_style.dart';
import '../utils/date_format.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key, required this.controller});

  final VisitsController controller;

  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  static const int _maxPhotoBytes = 2 * 1024 * 1024;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _shopController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _noteFocus = FocusNode();
  final ImagePicker _picker = ImagePicker();

  VisitOutcome? _outcome;
  bool _showOutcomeError = false;
  bool _saving = false;
  bool _pickingPhoto = false;
  Uint8List? _photoBytes;

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    if (_pickingPhoto) {
      return;
    }
    final source = await showModalBottomSheet<_PhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _PhotoSourceSheet(),
    );
    if (source == null || !mounted) {
      return;
    }

    setState(() => _pickingPhoto = true);
    try {
      final picked = await _picker.pickImage(
        source: source == _PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 72,
      );
      if (picked == null) {
        return;
      }
      final bytes = await picked.readAsBytes();
      if (!mounted) {
        return;
      }
      if (bytes.isEmpty) {
        _showMessage('That photo could not be read. Try another one.');
        return;
      }
      if (bytes.length > _maxPhotoBytes) {
        _showMessage('That photo is too large. Try a smaller one.');
        return;
      }
      setState(() => _photoBytes = bytes);
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Could not open photos on this device. You can still save without one.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _pickingPhoto = false);
      }
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    final outcome = _outcome;
    if (outcome == null) {
      setState(() => _showOutcomeError = true);
    }
    if (!formValid || outcome == null) {
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.controller.addVisit(
        shopName: _shopController.text,
        outcome: outcome,
        note: _noteController.text,
        photoBase64: _photoBytes == null ? null : base64Encode(_photoBytes!),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      _showMessage("Couldn't save this visit. Your entry is still here.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('close-log-visit'),
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 40,
                      height: 40,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.card,
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.forestTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          size: 11.5,
                          color: AppColors.forest,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'SAVED HERE FIRST',
                          style: TextStyle(
                            fontSize: 8.7,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.forest,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'NEW VISIT · ${formatTime(controller.currentTime).toUpperCase()}',
                style: const TextStyle(
                  fontSize: 10.8,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.forest,
                  letterSpacing: 1.35,
                ),
              ),
              const SizedBox(height: 7),
              const _LogHeadline(),
              const SizedBox(height: 8),
              const Text(
                'A few quick details. It saves on this phone the moment you tap Save.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 22),
              const _FieldLabel(title: 'SHOP NAME'),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('shop-name-field'),
                controller: _shopController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                maxLength: 80,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onFieldSubmitted: (_) => _noteFocus.requestFocus(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
                decoration: const InputDecoration(
                  hintText: 'e.g. Sharma General Store',
                  counterText: '',
                  prefixIcon: Icon(
                    Icons.storefront_outlined,
                    size: 19,
                    color: AppColors.inkFaint,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Add the shop name to continue.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              const _FieldLabel(title: 'HOW DID IT GO?'),
              const SizedBox(height: 9),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final outcome in VisitOutcome.values)
                    _OutcomeChip(
                      outcome: outcome,
                      selected: _outcome == outcome,
                      onTap: () {
                        setState(() {
                          _outcome = outcome;
                          _showOutcomeError = false;
                        });
                      },
                    ),
                ],
              ),
              if (_showOutcomeError)
                const Padding(
                  padding: EdgeInsets.only(top: 9),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 14,
                        color: AppColors.rust,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Pick an outcome to continue.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: AppColors.rust,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_outcome != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _outcome!.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _outcome!.description,
                        style: TextStyle(
                          fontSize: 11.8,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: _outcome!.color,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              const _FieldLabel(title: 'NOTE', hint: 'Optional'),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('note-field'),
                controller: _noteController,
                focusNode: _noteFocus,
                minLines: 3,
                maxLines: 5,
                maxLength: 400,
                textCapitalization: TextCapitalization.sentences,
                onEditingComplete: () => FocusScope.of(context).unfocus(),
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
                decoration: const InputDecoration(
                  hintText: 'What did you learn? Anything to follow up on?',
                  counterText: '',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 18),
              const _FieldLabel(title: 'SHOP FRONT', hint: 'Optional'),
              const SizedBox(height: 8),
              _PhotoField(
                photoBytes: _photoBytes,
                isPicking: _pickingPhoto,
                onAdd: _choosePhoto,
                onRemove: () => setState(() => _photoBytes = null),
              ),
              const SizedBox(height: 18),
              const _LocalSaveNote(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.paper,
          border: Border(
            top: BorderSide(color: AppColors.line.withValues(alpha: 0.75)),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(22, 11, 22, 12),
        child: SafeArea(
          top: false,
          child: FilledButton.icon(
            key: const ValueKey('save-visit-button'),
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 21),
            label: Text(_saving ? 'Saving…' : 'Save visit'),
          ),
        ),
      ),
    );
  }
}

class _LogHeadline extends StatelessWidget {
  const _LogHeadline();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            'Log a',
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontSize: 46,
              height: 1.05,
              color: AppColors.ink,
              letterSpacing: -0.4,
            ),
          ),
          SizedBox(width: 9),
          Text(
            'visit',
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontStyle: FontStyle.italic,
              fontSize: 46,
              height: 1.05,
              color: AppColors.forest,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10.8,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.inkSoft,
            letterSpacing: 1.3,
          ),
        ),
        if (hint != null) ...[
          const SizedBox(width: 7),
          Text(
            hint!.toUpperCase(),
            style: const TextStyle(
              fontSize: 9.5,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: AppColors.inkFaint,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

class _OutcomeChip extends StatelessWidget {
  const _OutcomeChip({
    required this.outcome,
    required this.selected,
    required this.onTap,
  });

  final VisitOutcome outcome;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : outcome.color;
    final background = selected ? outcome.color : outcome.softColor;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey<String>('outcome-${outcome.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(999),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: outcome.color.withValues(alpha: 0.24),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(outcome.icon, size: 15, color: foreground),
                const SizedBox(width: 6),
                Text(
                  outcome.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoField extends StatelessWidget {
  const _PhotoField({
    required this.photoBytes,
    required this.isPicking,
    required this.onAdd,
    required this.onRemove,
  });

  final Uint8List? photoBytes;
  final bool isPicking;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final bytes = photoBytes;
    if (bytes == null) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.lineStrong),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('add-photo-button'),
            onTap: isPicking ? null : onAdd,
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 92,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.forestTint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: isPicking
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.camera_alt_outlined,
                              size: 20,
                              color: AppColors.forest,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPicking
                                ? 'Opening photos…'
                                : 'Add a shop front photo',
                            style: const TextStyle(
                              fontSize: 13.2,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              letterSpacing: -0.15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isPicking
                                ? 'Choose a photo in the window.'
                                : 'Camera or gallery',
                            style: const TextStyle(
                              fontSize: 11.4,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 21,
                      color: AppColors.inkFaint,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(bytes, fit: BoxFit.cover),
            if (isPicking)
              ColoredBox(
                color: AppColors.ink.withValues(alpha: 0.32),
                child: const Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                key: const ValueKey('remove-photo-button'),
                onPressed: isPicking ? null : onRemove,
                tooltip: 'Remove photo',
                icon: const Icon(Icons.close_rounded, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.ink.withValues(alpha: 0.72),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.ink.withValues(alpha: 0.4),
                  shape: const CircleBorder(),
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              child: Material(
                color: AppColors.ink.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  key: const ValueKey('replace-photo-button'),
                  onTap: isPicking ? null : onAdd,
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.photo_camera_outlined,
                          size: 14,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Replace photo',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalSaveNote extends StatelessWidget {
  const _LocalSaveNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.forestTint.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.lock_rounded, size: 15, color: AppColors.forest),
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Saved here first. ',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: 'Sync happens after, and retries until it gets through.',
                  ),
                ],
              ),
              style: TextStyle(
                fontSize: 11.6,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _PhotoSource { camera, gallery }

class _PhotoSourceSheet extends StatelessWidget {
  const _PhotoSourceSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 2, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ADD SHOP FRONT',
              style: TextStyle(
                fontSize: 10.5,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.forest,
                letterSpacing: 1.35,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add a photo',
              style: TextStyle(
                fontFamily: 'InstrumentSerif',
                fontSize: 30,
                height: 1.1,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Take a fresh photo of the shop front or choose one you already have.',
              style: TextStyle(
                fontSize: 12.6,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 16),
            _SourceOption(
              key: const ValueKey('photo-source-camera'),
              icon: Icons.camera_alt_rounded,
              title: 'Take a photo',
              subtitle: 'Open the camera',
              onTap: () => Navigator.of(context).pop(_PhotoSource.camera),
            ),
            const SizedBox(height: 10),
            _SourceOption(
              key: const ValueKey('photo-source-gallery'),
              icon: Icons.photo_library_rounded,
              title: 'Choose from gallery',
              subtitle: 'Pick a photo from this device',
              onTap: () => Navigator.of(context).pop(_PhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Icon(icon, size: 19, color: AppColors.forest),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.4,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.inkFaint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
