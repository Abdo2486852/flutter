
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../models/user_profile.dart';
import '../providers/profile_provider.dart';
import '../widgets/bottom_nav_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {

  // ── Local Edit State ──────────────────────────────────────────
  late UserProfile _editProfile;
  bool             _isEditing = false;
  bool             _isSaving  = false;
  bool             _isSaved   = false;

  // ── Text Controllers ──────────────────────────────────────────
  late final TextEditingController _nameCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;

  // ── Animation ─────────────────────────────────────────────────
  late final AnimationController _controller;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();

    // Initialize local edit state from provider
    final provider = context.read<ProfileProvider>();
    _editProfile = provider.profile;

    _nameCtrl = TextEditingController(text: _editProfile.name);
    _heightCtrl = TextEditingController(text: _editProfile.height.toStringAsFixed(0));
    _weightCtrl = TextEditingController(text: _editProfile.weight.toStringAsFixed(0));

    _controller = AnimationController(
       vsync:    this,
       duration: const Duration(milliseconds: 500),
    );
    _fadeAnim  = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end:   Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(
      const Duration(milliseconds: 80),
      () { if (mounted) _controller.forward(); },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────

  void _toggleEditMode() {
    if (_isEditing) {
      // Cancel edit mode - revert back to provider state
      final provider = context.read<ProfileProvider>();
      setState(() {
        _isEditing   = false;
        _editProfile = provider.profile;
        _nameCtrl.text   = _editProfile.name;
        _heightCtrl.text = _editProfile.height.toStringAsFixed(0);
        _weightCtrl.text = _editProfile.weight.toStringAsFixed(0);
      });
    } else {
      // Enter edit mode
      setState(() => _isEditing = true);
    }
  }

  void _toggleColor(String name) {
    if (!_isEditing) return;
    final current = List<String>.from(_editProfile.favoriteColors);
    current.contains(name) ? current.remove(name) : current.add(name);
    setState(() => _editProfile = _editProfile.copyWith(favoriteColors: current));
  }

  void _toggleOccasion(String name) {
    if (!_isEditing) return;
    final current = List<String>.from(_editProfile.occasions);
    current.contains(name) ? current.remove(name) : current.add(name);
    setState(() => _editProfile = _editProfile.copyWith(occasions: current));
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();

    final h = double.tryParse(_heightCtrl.text);
    final w = double.tryParse(_weightCtrl.text);
    final n = _nameCtrl.text.trim();

    if (h == null || w == null || n.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:         const Text('Please enter valid name, height and weight'),
          backgroundColor: AppColors.error,
          behavior:        SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
        ),
      );
      return;
    }

    setState(() { _isSaving = true; _isSaved = false; });
    
    // Simulate network/storage delay
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    // Apply text fields to local state
    _editProfile = _editProfile.copyWith(name: n, height: h, weight: w);

    // Save to global provider
    context.read<ProfileProvider>().updateProfile(_editProfile);

    setState(() {
      _isSaving  = false;
      _isSaved   = true;
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Profile saved!'),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior:        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
    );

    // Reset the "saved" badge after 2s
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isSaved = false);
    });
  }

  Future<void> _pickImage() async {
    if (!_isEditing) return;
    // For now, we simulate image picking by setting a dummy path or leaving it null.
    // In a real app, you would use image_picker here.
    // As per user request, we act as if an image was picked.
    // For demonstration of UI logic, we toggle between a mock path and null.
    setState(() {
      if (_editProfile.imagePath != null) {
         _editProfile = _editProfile.copyWith(clearImage: true);
      } else {
         _editProfile = _editProfile.copyWith(imagePath: 'mock/path/to/image.jpg');
      }
    });
  }


  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // We listen to provider changes just in case they happen from outside,
    // though typically they only happen when we call updateProfile.
    final globalProfile = context.watch<ProfileProvider>().profile;
    
    // If we're not editing, keep local state synced with global state
    if (!_isEditing && !_isSaving) {
       _editProfile = globalProfile;
       // Only update text controllers if they don't have focus, to prevent cursor snapping,
       // but typically we aren't focused when not editing anyway.
       if (_nameCtrl.text != _editProfile.name) {
           _nameCtrl.text = _editProfile.name;
       }
       final hStr = _editProfile.height.toStringAsFixed(0);
       if (_heightCtrl.text != hStr) _heightCtrl.text = hStr;
       final wStr = _editProfile.weight.toStringAsFixed(0);
       if (_weightCtrl.text != wStr) _weightCtrl.text = wStr;
    }

    return Scaffold(
      backgroundColor: AppColors.background,

      // ── AppBar ────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation:       0,
        automaticallyImplyLeading: false, // Remove back arrow
        centerTitle: true,
        title: const Text(
          'Body Profile',
          style: TextStyle(
            fontSize:   18,
            fontWeight: FontWeight.w700,
            color:      AppColors.textPrimary,
          ),
        ),
        actions: [
          // Save indicator
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isSaved
                ? Container(
                    key:     const ValueKey('saved'),
                    margin:  const EdgeInsets.only(right: AppSpacing.md),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                    decoration: BoxDecoration(
                      color:        const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded, color: Colors.green, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Saved',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ],
      ),

      // ── Body ──────────────────────────────────────────────────
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SlideTransition(
          position: _slideAnim,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const SizedBox(height: AppSpacing.md),

                   // ── Avatar banner ──────────────────────────
                   _AvatarBanner(
                     profile: _editProfile,
                     isEditing: _isEditing,
                     nameController: _nameCtrl,
                     onPickImage: _pickImage,
                     onToggleEdit: _toggleEditMode,
                   ),
                   const SizedBox(height: AppSpacing.md),

                  // ── Section: Measurements ──────────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Measurements'),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(child: _MeasurementField(label: 'Height (cm)', controller: _heightCtrl, hint: '170', enabled: _isEditing)),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: _MeasurementField(label: 'Weight (kg)', controller: _weightCtrl, hint: '65', enabled: _isEditing)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Section: Body Type ─────────────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Body Type'),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing:     AppSpacing.sm,
                          runSpacing:  AppSpacing.sm,
                          children: UserProfile.bodyTypeOptions.map((type) {
                            final isSelected = type == _editProfile.bodyType;
                            return _ChipSelector(
                              label: type,
                              isSelected: isSelected,
                              isEnabled: _isEditing,
                              onTap: () => setState(() => _editProfile = _editProfile.copyWith(bodyType: type)),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Section: Skin Tone ─────────────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Skin Tone'),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing:     AppSpacing.sm,
                          runSpacing:  AppSpacing.sm,
                          children: UserProfile.skinTones.map((tone) {
                            final isSelected = tone == _editProfile.skinTone;
                            return _ChipSelector(
                               label: tone,
                               isSelected: isSelected,
                               isEnabled: _isEditing,
                               onTap: () => setState(() => _editProfile = _editProfile.copyWith(skinTone: tone)),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Section: Favourite Colors ──────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             _sectionTitle('Favorite Colors'),
                             Text('${_editProfile.favoriteColors.length} selected', style: AppTextStyles.bodySmall),
                           ],
                         ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing:    AppSpacing.md,
                          runSpacing: AppSpacing.md,
                          children: UserProfile.colorSwatches.map((swatch) {
                            final isSelected = _editProfile.favoriteColors.contains(swatch.name);
                            return _ColorSwatchButton(
                              swatch:     swatch,
                              isSelected: isSelected,
                              isEnabled:  _isEditing,
                              onTap:      () => _toggleColor(swatch.name),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Section: Occasion ──────────────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Occasion'),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing:    AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: UserProfile.occasionOptions.map((occ) {
                            final isSelected = _editProfile.occasions.contains(occ);
                            return _ChipSelector(
                               label: occ,
                               isSelected: isSelected,
                               isEnabled: _isEditing,
                               onTap: () => _toggleOccasion(occ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Section: Style Personality ─────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Style Personality'),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing:    AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: UserProfile.styleOptions.map((style) {
                            final isSelected = style == _editProfile.stylePersonality;
                            return _ChipSelector(
                               label: style,
                               isSelected: isSelected,
                               isEnabled: _isEditing,
                               onTap: () => setState(() => _editProfile = _editProfile.copyWith(stylePersonality: style)),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Save Profile button (Only visible in edit mode) ─
                  if (_isEditing)
                    AnimatedOpacity(
                      opacity: _isEditing ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: SizedBox(
                        width:  double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _onSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                            elevation: 0,
                          ),
                          child: _isSaving
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width:  20, height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                    ),
                                    SizedBox(width: AppSpacing.sm),
                                    Text('Saving…', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                                  ],
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.save_rounded, color: Colors.white, size: 20),
                                    SizedBox(width: AppSpacing.sm),
                                    Text('Save Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                                  ],
                                ),
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),

      // ── Bottom Navigation Bar ──────────────────────────────────
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 4),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize:   16,
          fontWeight: FontWeight.w700,
          color:      AppColors.textPrimary,
        ),
      );
}

// ─────────────────────────────────────────────────────────────────
// White card that wraps each section
// ─────────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Reusable Chip Selector for Body Type, Skin Tone, etc.
// ─────────────────────────────────────────────────────────────────
class _ChipSelector extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  const _ChipSelector({
     required this.label,
     required this.isSelected,
     required this.isEnabled,
     required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected 
              ? (isEnabled ? AppColors.primary : AppColors.primary.withValues(alpha: 0.7)) 
              : AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isSelected && isEnabled
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize:   13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textPrimary.withValues(alpha: isEnabled ? 1 : 0.5),
          ),
        ),
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────
// Height / Weight numeric text field
// ─────────────────────────────────────────────────────────────────
class _MeasurementField extends StatelessWidget {
  final String                 label;
  final TextEditingController  controller;
  final String                 hint;
  final bool                   enabled;

  const _MeasurementField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize:   13,
            fontWeight: FontWeight.w600,
            color:      AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs + 2),
        TextFormField(
          controller:   controller,
          enabled:      enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign:    TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}\.?\d{0,1}'))],
          style: TextStyle(
            fontSize:   18,
            fontWeight: FontWeight.w700,
            color:      AppColors.textPrimary.withValues(alpha: enabled ? 1 : 0.5),
          ),
          decoration: InputDecoration(
            hintText:    hint,
            hintStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textHint),
            filled:    true,
            fillColor: enabled ? AppColors.background : AppColors.background.withValues(alpha: 0.5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Colour swatch circle button
// ─────────────────────────────────────────────────────────────────
class _ColorSwatchButton extends StatelessWidget {
  final AppColorSwatch swatch;
  final bool         isSelected;
  final bool         isEnabled;
  final VoidCallback onTap;

  const _ColorSwatchButton({
    required this.swatch,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Circle ──────────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width:    46,
              height:   46,
              decoration: BoxDecoration(
                color:  swatch.color,
                shape:  BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : swatch.hasBorder
                          ? AppColors.border
                          : Colors.transparent,
                  width: isSelected ? 3.0 : 1.5,
                ),
                boxShadow: isSelected && isEnabled
                    ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, 2))]
                    : [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size:  20,
                      color: swatch.hasBorder ? AppColors.primary : Colors.white,
                    )
                  : null,
            ),
            const SizedBox(height: 4),

            // ── Label ───────────────────────────────────────
            Text(
              swatch.name,
              style: TextStyle(
                fontSize:   9.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Avatar banner — top of profile screen
// ─────────────────────────────────────────────────────────────────
class _AvatarBanner extends StatelessWidget {
  final UserProfile profile;
  final bool isEditing;
  final TextEditingController nameController;
  final VoidCallback onPickImage;
  final VoidCallback onToggleEdit;

  const _AvatarBanner({
    required this.profile,
    required this.isEditing,
    required this.nameController,
    required this.onPickImage,
    required this.onToggleEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Avatar circle ─────────────────────────────────
          GestureDetector(
            onTap: onPickImage,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: profile.imagePath != null
                      ? Container(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          child: const Icon(Icons.person, color: Colors.white, size: 40),
                        )
                      : const Icon(Icons.person_rounded, size: 40, color: Colors.white),
                ),
                if (isEditing)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.primary),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // ── Stats ─────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isEditing)
                  SizedBox(
                    height: 38,
                    child: TextFormField(
                      controller: nameController,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Your Name',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
                        contentPadding: EdgeInsets.only(bottom: 6),
                      ),
                    ),
                  )
                else
                  Text(
                    profile.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${profile.height.toStringAsFixed(0)} cm  •  ${profile.weight.toStringAsFixed(0)} kg',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${profile.skinTone}  •  ${profile.bodyType}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),

          // ── Edit icon ─────────────────────────────────────
          GestureDetector(
            onTap: onToggleEdit,
            child: Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                color: isEditing ? Colors.white.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                isEditing ? Icons.close_rounded : Icons.edit_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

