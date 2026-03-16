import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/clothing_item.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/wardrobe_item_card.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen>
    with SingleTickerProviderStateMixin {

  // ── State ────────────────────────────────────────────────────
  String _selectedFilter = 'All';
  late List<ClothingItem> _items;

  // ── Animation ────────────────────────────────────────────────
  late final AnimationController _controller;
  late final Animation<double>    _fadeAnim;
  late final Animation<Offset>    _slideAnim;

  // ── Filter chip definitions ──────────────────────────────────
  static const List<String> _filters = [
    'All',
    ClothingItem.catTops,
    ClothingItem.catBottoms,
    ClothingItem.catShoes,
    ClothingItem.catJackets,
    ClothingItem.catDresses,
    ClothingItem.catAcc,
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

  // ── Computed ─────────────────────────────────────────────────
  List<ClothingItem> get _filteredItems => _selectedFilter == 'All'
      ? _items
      : _items.where((e) => e.category == _selectedFilter).toList();

  // ── Detail bottom sheet ──────────────────────────────────────
  void _showItemDetail(ClothingItem item) {
    showModalBottomSheet(
      context:           context,
      isScrollControlled: true,
      backgroundColor:   Colors.transparent,
      builder:           (_) => _ItemDetailSheet(
        item: item,
        onDelete: () {
          Navigator.pop(context);
          setState(() => _items.removeWhere((e) => e.id == item.id));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text('${item.name} removed'),
              backgroundColor: AppColors.primary,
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
        },
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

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
          'My Wardrobe',
          style: TextStyle(
            fontSize:   18,
            fontWeight: FontWeight.w700,
            color:      AppColors.textPrimary,
          ),
        ),
        actions: [
          // Item count badge
          Container(
            margin: const EdgeInsets.only(right: AppSpacing.md),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical:   AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color:        AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              '${_items.length} items',
              style: const TextStyle(
                fontSize:   12,
                fontWeight: FontWeight.w600,
                color:      AppColors.primary,
              ),
            ),
          ),
        ],
      ),

      // ── Body ─────────────────────────────────────────────────
      body: SlideTransition(
        position: _slideAnim,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),

              // ── Filter chips row ──────────────────────────
              _FilterChipRow(
                filters:        _filters,
                selectedFilter: _selectedFilter,
                onSelect: (f) => setState(() => _selectedFilter = f),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Grid or empty state ───────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? _EmptyFilterState(filter: _selectedFilter)
                    : GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.xxl,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:   3,
                          mainAxisSpacing:  AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 0.78,
                        ),
                        itemCount:   filtered.length,
                        itemBuilder: (context, i) => WardrobeItemCard(
                          item:  filtered[i],
                          onTap: () => _showItemDetail(filtered[i]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),

      // ── Bottom Navigation Bar ─────────────────────────────────
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Filter Chip Row
// ─────────────────────────────────────────────────────────────────
class _FilterChipRow extends StatelessWidget {
  final List<String> filters;
  final String       selectedFilter;
  final ValueChanged<String> onSelect;

  const _FilterChipRow({
    required this.filters,
    required this.selectedFilter,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics:         const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount:   filters.length,
        itemBuilder: (context, i) {
          final filter     = filters[i];
          final isSelected = filter == selectedFilter;
          return GestureDetector(
            onTap: () => onSelect(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve:    Curves.easeOut,
              margin:   const EdgeInsets.only(right: AppSpacing.sm),
              padding:  const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical:   AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color:      AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset:     const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Text(
                filter,
                style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Item Detail Bottom Sheet
// ─────────────────────────────────────────────────────────────────
class _ItemDetailSheet extends StatelessWidget {
  final ClothingItem item;
  final VoidCallback onDelete;

  const _ItemDetailSheet({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        left:   AppSpacing.lg,
        right:  AppSpacing.lg,
        top:    AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ──────────────────────────────────────
          Container(
            width:  40,
            height: 4,
            decoration: BoxDecoration(
              color:        AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Large emoji ──────────────────────────────────────
          Container(
            width:  100,
            height: 100,
            decoration: BoxDecoration(
              color:        AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            alignment: Alignment.center,
            child: Text(item.emoji, style: const TextStyle(fontSize: 52)),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Name ─────────────────────────────────────────────
          Text(item.name, style: AppTextStyles.headlineLarge),
          const SizedBox(height: AppSpacing.xs),

          // ── Category chip ────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical:   AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color:        AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              item.category,
              style: const TextStyle(
                fontSize:   12,
                fontWeight: FontWeight.w600,
                color:      AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Action buttons ───────────────────────────────────
          Row(
            children: [
              // Wear Today
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon:  const Icon(Icons.checkroom_rounded, size: 18),
                    label: const Text('Wear Today'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation:       0,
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
              const SizedBox(width: AppSpacing.sm),

              // Delete
              SizedBox(
                height: 50,
                width:  50,
                child: OutlinedButton(
                  onPressed: onDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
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
// Empty state when filter returns no results
// ─────────────────────────────────────────────────────────────────
class _EmptyFilterState extends StatelessWidget {
  final String filter;
  const _EmptyFilterState({required this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color:        AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size:  48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No $filter items yet',
            style: AppTextStyles.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Upload some clothes to get started',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}
