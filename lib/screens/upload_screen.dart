import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/clothing_item.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/category_card.dart';
import '../widgets/recently_added_card.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen>
    with SingleTickerProviderStateMixin {

  // ── State ────────────────────────────────────────────────────
  int  _selectedCategoryIndex = 0;
  bool _isUploading            = false;

  // Mutable local copy of wardrobe items (simulates adding new ones)
  late List<ClothingItem> _items;

  // ── Animation ────────────────────────────────────────────────
  late final AnimationController _controller;
  late final Animation<double>    _fadeAnim;
  late final Animation<Offset>    _slideAnim;

  // ── Category definitions ─────────────────────────────────────
  static const List<_CategoryDef> _categories = [
    _CategoryDef(emoji: '👕', label: 'Tops'),
    _CategoryDef(emoji: '👖', label: 'Bottoms'),
    _CategoryDef(emoji: '👟', label: 'Shoes'),
    _CategoryDef(emoji: '🧥', label: 'Jackets'),
    _CategoryDef(emoji: '👗', label: 'Dresses'),
    _CategoryDef(emoji: '⌚', label: 'Accessories'),
  ];

  @override
  void initState() {
    super.initState();
    _items = List.from(ClothingItem.sampleItems);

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
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────

  /// Items sorted newest-first for the "Recently Added" section
  List<ClothingItem> get _recentItems {
    final sorted = [..._items]
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return sorted.take(5).toList();
  }

  Map<String, int> get _counts =>
      ClothingItem.countByCategory(_items);

  /// Simulates picking from camera / gallery
  Future<void> _handleUpload({required bool isCamera}) async {
    setState(() => _isUploading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    // Add a fake new item to demonstrate the UI updating
    final category = _categories[_selectedCategoryIndex].label;
    final newItem = ClothingItem(
      id:        DateTime.now().millisecondsSinceEpoch.toString(),
      name:      '${isCamera ? 'Photo' : 'Uploaded'} Item',
      category:  category,
      emoji:     _categories[_selectedCategoryIndex].emoji,
      addedAt:   DateTime.now(),
    );

    setState(() {
      _items.add(newItem);
      _isUploading = false;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Item added to $category!'),
        backgroundColor:  AppColors.primary,
        behavior:         SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }

  void _handleDelete(ClothingItem item) {
    setState(() => _items.removeWhere((e) => e.id == item.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:         Text('${item.name} removed'),
        backgroundColor: AppColors.textSecondary,
        behavior:        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        action: SnackBarAction(
          label:     'Undo',
          textColor: Colors.white,
          onPressed: () => setState(() => _items.add(item)),
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ── AppBar ───────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation:       0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color:        AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: [
                BoxShadow(
                  color:      Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset:     const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size:  18,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        title: const Text(
          'Upload Clothes',
          style: TextStyle(
            fontSize:   18,
            fontWeight: FontWeight.w700,
            color:      AppColors.textPrimary,
          ),
        ),
      ),

      // ── Body ─────────────────────────────────────────────────
      body: SlideTransition(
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

                // ── Upload area card ────────────────────────
                _UploadAreaCard(
                  isUploading: _isUploading,
                  onTakePhoto: () => _handleUpload(isCamera: true),
                  onUpload:    () => _handleUpload(isCamera: false),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ── Categories section ──────────────────────
                const _SectionHeader(title: 'Categories'),
                const SizedBox(height: AppSpacing.sm + 2),
                SizedBox(
                  height: 118,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics:         const BouncingScrollPhysics(),
                    itemCount:       _categories.length,
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      return CategoryCard(
                        emoji:      cat.emoji,
                        label:      cat.label,
                        itemCount:  _counts[cat.label] ?? 0,
                        isSelected: i == _selectedCategoryIndex,
                        onTap: () =>
                            setState(() => _selectedCategoryIndex = i),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ── Recently Added section ──────────────────
                _SectionHeader(
                  title: 'Recently Added',
                  trailing: Text(
                    '${_recentItems.length} items',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),

                if (_recentItems.isEmpty)
                  _EmptyRecentState()
                else
                  ListView.builder(
                    shrinkWrap:  true,
                    physics:     const NeverScrollableScrollPhysics(),
                    itemCount:   _recentItems.length,
                    itemBuilder: (context, i) => RecentlyAddedCard(
                      item:     _recentItems[i],
                      onDelete: () => _handleDelete(_recentItems[i]),
                    ),
                  ),

                // Bottom clearance for nav bar
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),

      // ── Bottom Navigation Bar ─────────────────────────────────
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Upload Area Card
// ─────────────────────────────────────────────────────────────────
class _UploadAreaCard extends StatelessWidget {
  final bool         isUploading;
  final VoidCallback onTakePhoto;
  final VoidCallback onUpload;

  const _UploadAreaCard({
    required this.isUploading,
    required this.onTakePhoto,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.border,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Icon ──────────────────────────────────────────
          Container(
            width:  68,
            height: 68,
            decoration: BoxDecoration(
              color:        AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: isUploading
                ? const Center(
                    child: SizedBox(
                      width:  28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color:       AppColors.primary,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.add_photo_alternate_outlined,
                    size:  34,
                    color: AppColors.primary,
                  ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Caption ───────────────────────────────────────
          Text(
            isUploading
                ? 'Processing your item…'
                : 'Add a new clothing item to your wardrobe',
            style: const TextStyle(
              fontSize:   13,
              fontWeight: FontWeight.w400,
              color:      AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Buttons row ───────────────────────────────────
          Row(
            children: [
              // Take Photo — filled burgundy
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: isUploading ? null : onTakePhoto,
                    icon:  const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Take Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),

              // Upload — outlined
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: isUploading ? null : onUpload,
                    icon:  const Icon(Icons.upload_rounded, size: 18),
                    label: const Text('Upload'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      textStyle: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Section header with optional trailing widget
// ─────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String  title;
  final Widget? trailing;
  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize:   17,
            fontWeight: FontWeight.w700,
            color:      AppColors.textPrimary,
          ),
        ),
        ?trailing,
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Empty state for Recently Added
// ─────────────────────────────────────────────────────────────────
class _EmptyRecentState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color:        AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Icon(
              Icons.checkroom_outlined,
              size:  36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'No items yet',
            style: TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.w600,
              color:      AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Take a photo or upload an image\nto add your first item',
            style:     AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Local category definition model
// ─────────────────────────────────────────────────────────────────
class _CategoryDef {
  final String emoji;
  final String label;
  const _CategoryDef({required this.emoji, required this.label});
}
