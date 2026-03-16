import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/outfit_option_card.dart';

class OutfitScreen extends StatefulWidget {
  const OutfitScreen({super.key});

  @override
  State<OutfitScreen> createState() => _OutfitScreenState();
}

class _OutfitScreenState extends State<OutfitScreen>
    with SingleTickerProviderStateMixin {

  // ── State ────────────────────────────────────────────────────
  int  _selectedOption = 0;
  bool _isGenerating   = false;

  // ── Animation ────────────────────────────────────────────────
  late final AnimationController _controller;
  late final Animation<double>    _fadeAnim;
  late final Animation<Offset>    _slideAnim;

  // ── Option definitions ───────────────────────────────────────
  static const List<_OutfitOption> _options = [
    _OutfitOption(
      icon:        Icons.shopping_bag_outlined,
      title:       'Use My Wardrobe',
      description: 'Create an outfit using only clothes that I own.',
    ),
    _OutfitOption(
      icon:        Icons.auto_awesome_rounded,
      title:       'AI Full Outfit Suggestion',
      description: "Suggest a stylish outfit even if I don't own the items.",
    ),
    _OutfitOption(
      icon:        Icons.shuffle_rounded,
      title:       'Mix & Match',
      description: 'Combine my wardrobe with new AI suggestions.',
    ),
  ];

  @override
  void initState() {
    super.initState();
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

  // ── Generate outfit ──────────────────────────────────────────
  Future<void> _onGenerateOutfit() async {
    setState(() => _isGenerating = true);
    // Simulate AI generation delay
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    setState(() => _isGenerating = false);
    _showGeneratedOutfitSheet();
  }

  // ── Generated outfit result bottom sheet ─────────────────────
  void _showGeneratedOutfitSheet() {
    final modeName = _options[_selectedOption].title;
    showModalBottomSheet(
      context:           context,
      isScrollControlled: true,
      backgroundColor:   Colors.transparent,
      builder: (_) => _GeneratedOutfitSheet(
        modeName: modeName,
        items:    _selectedOption == 1
            ? _aiFullOutfitItems()
            : _wardrobeBasedItems(),
      ),
    );
  }

  List<_OutfitPiece> _wardrobeBasedItems() => [
    const _OutfitPiece(emoji: '👔', name: 'White Shirt',   category: 'Tops'),
    const _OutfitPiece(emoji: '👖', name: 'Black Chinos',  category: 'Bottoms'),
    const _OutfitPiece(emoji: '👟', name: 'White Sneakers',category: 'Shoes'),
    const _OutfitPiece(emoji: '🧥', name: 'Beige Blazer',  category: 'Jackets'),
  ];

  List<_OutfitPiece> _aiFullOutfitItems() => [
    const _OutfitPiece(emoji: '🎽', name: 'Linen Crew Tee',   category: 'Tops'),
    const _OutfitPiece(emoji: '🩳', name: 'Tailored Shorts',  category: 'Bottoms'),
    const _OutfitPiece(emoji: '👞', name: 'Suede Loafers',    category: 'Shoes'),
    const _OutfitPiece(emoji: '⌚', name: 'Minimalist Watch', category: 'Acc.'),
  ];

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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get Outfit',
              style: TextStyle(
                fontSize:   18,
                fontWeight: FontWeight.w700,
                color:      AppColors.textPrimary,
              ),
            ),
            Text(
              'Choose recommendation type',
              style: TextStyle(
                fontSize:   11,
                fontWeight: FontWeight.w400,
                color:      AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),

      // ── Body ─────────────────────────────────────────────────
      body: SlideTransition(
        position: _slideAnim,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),

                // ── Option cards ──────────────────────────────
                Expanded(
                  child: ListView.separated(
                    physics:       const NeverScrollableScrollPhysics(),
                    shrinkWrap:    true,
                    itemCount:     _options.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm + 2),
                    itemBuilder: (context, i) => OutfitOptionCard(
                      icon:        _options[i].icon,
                      title:       _options[i].title,
                      description: _options[i].description,
                      isSelected:  i == _selectedOption,
                      onTap: () => setState(() => _selectedOption = i),
                    ),
                  ),
                ),

                // ── Occasion quick-filter row ─────────────────
                const _OccasionRow(),
                const SizedBox(height: AppSpacing.md),

                // ── Generate button ───────────────────────────
                _GenerateButton(
                  isGenerating: _isGenerating,
                  onPressed:    _onGenerateOutfit,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),

      // ── Bottom Navigation Bar ─────────────────────────────────
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Occasion quick-filter row
// ─────────────────────────────────────────────────────────────────
class _OccasionRow extends StatefulWidget {
  const _OccasionRow();

  @override
  State<_OccasionRow> createState() => _OccasionRowState();
}

class _OccasionRowState extends State<_OccasionRow> {
  int _selected = 0;
  static const List<String> _occasions = ['Casual', 'Business', 'Formal', 'Sport'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            'Occasion',
            style: TextStyle(
              fontSize:   14,
              fontWeight: FontWeight.w700,
              color:      AppColors.textPrimary,
            ),
          ),
        ),
        Row(
          children: List.generate(_occasions.length, (i) {
            final isSelected = i == _selected;
            return GestureDetector(
              onTap: () => setState(() => _selected = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin:   const EdgeInsets.only(right: AppSpacing.sm),
                padding:  const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical:   AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  _occasions[i],
                  style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w600,
                    color:      isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Generate Outfit Button
// ─────────────────────────────────────────────────────────────────
class _GenerateButton extends StatelessWidget {
  final bool         isGenerating;
  final VoidCallback onPressed;

  const _GenerateButton({
    required this.isGenerating,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isGenerating ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          elevation: 0,
        ),
        child: isGenerating
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width:  20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color:       Colors.white,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'Generating outfit…',
                    style: TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w600,
                      color:      Colors.white,
                    ),
                  ),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size:  20,
                    color: Colors.white,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'Generate Outfit',
                    style: TextStyle(
                      fontSize:   16,
                      fontWeight: FontWeight.w700,
                      color:      Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Generated Outfit Result Bottom Sheet
// ─────────────────────────────────────────────────────────────────
class _GeneratedOutfitSheet extends StatelessWidget {
  final String              modeName;
  final List<_OutfitPiece>  items;

  const _GeneratedOutfitSheet({
    required this.modeName,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Drag handle ──────────────────────────────────────
          Center(
            child: Container(
              width:  40,
              height: 4,
              decoration: BoxDecoration(
                color:        AppColors.border,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Header ───────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color:        AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                  size:  20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Outfit",
                      style: AppTextStyles.headlineSmall,
                    ),
                    Text(
                      modeName,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              // Regenerate icon
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:        AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    size:  20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Outfit pieces grid ───────────────────────────────
          GridView.builder(
            shrinkWrap:  true,
            physics:     const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount:   2,
              mainAxisSpacing:  AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 2.4,
            ),
            itemCount:   items.length,
            itemBuilder: (context, i) {
              final piece = items[i];
              return Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color:        AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Text(piece.emoji,
                        style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment:  MainAxisAlignment.center,
                        children: [
                          Text(
                            piece.name,
                            style: const TextStyle(
                              fontSize:   11,
                              fontWeight: FontWeight.w700,
                              color:      AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            piece.category,
                            style: AppTextStyles.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Save button ──────────────────────────────────────
          SizedBox(
            width:  double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation:       0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text(
                'Save Outfit',
                style: TextStyle(
                  fontSize:   15,
                  fontWeight: FontWeight.w700,
                  color:      Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Local data models
// ─────────────────────────────────────────────────────────────────
class _OutfitOption {
  final IconData icon;
  final String   title;
  final String   description;
  const _OutfitOption({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class _OutfitPiece {
  final String emoji;
  final String name;
  final String category;
  const _OutfitPiece({
    required this.emoji,
    required this.name,
    required this.category,
  });
}
