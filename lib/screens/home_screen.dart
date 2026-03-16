import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../main.dart' show AppRoutes;
import '../widgets/bottom_nav_bar.dart';
import '../widgets/weather_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/suggestion_card.dart';
import '../providers/profile_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ── Greeting helper ─────────────────────────────────────────
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ── Quick Action data ────────────────────────────────────────
  static const List<_QuickAction> _actions = [
    _QuickAction(
      icon: Icons.add_rounded,
      title: 'Upload Clothes',
      subtitle: 'New items',
      route: AppRoutes.upload,
    ),
    _QuickAction(
      icon: Icons.checkroom_rounded,
      title: 'My Wardrobe',
      subtitle: 'Browse collection',
      route: AppRoutes.wardrobe,
    ),
    _QuickAction(
      icon: Icons.auto_awesome_rounded,
      title: 'Get Outfit',
      subtitle: 'AI suggestions',
      route: AppRoutes.outfit,
    ),
    _QuickAction(
      icon: Icons.person_outline_rounded,
      title: 'My Profile',
      subtitle: 'Settings',
      route: AppRoutes.profile,
    ),
  ];

  // ── Today's Suggestion data ──────────────────────────────────
  static const List<_SuggestionItem> _suggestions = [
    _SuggestionItem(
      name: 'Floral Sun Dress',
      category: 'Dress',
      imagePath: 'assets/images/white_shirt.png',
      emoji: '👗',
    ),
    _SuggestionItem(
      name: 'White Denim Jacket',
      category: 'Jacket',
      imagePath: 'assets/images/beige_blazer.png',
      emoji: '🧥',
    ),
    _SuggestionItem(
      name: 'Tan Leather Sandals',
      category: 'Shoes',
      imagePath: 'assets/images/white_sneakers.png',
      emoji: '👡',
    ),
    _SuggestionItem(
      name: 'Black Chinos',
      category: 'Bottom',
      imagePath: 'assets/images/black_chinos.png',
      emoji: '👖',
    ),
    _SuggestionItem(
      name: 'Classic White Shirt',
      category: 'Top',
      imagePath: 'assets/images/white_shirt.png',
      emoji: '👔',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final profile = context.watch<ProfileProvider>().profile;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F2EE),
      body: SlideTransition(
        position: _slideAnim,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Top safe-area ──────────────────────────────────
              SliverToBoxAdapter(
                child: SizedBox(height: topPadding + 20),
              ),

              // ── Header: Greeting + Avatar ─────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: greeting
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_greeting,',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF888888),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${profile.name}!',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1C1C1C),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right: profile avatar
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.profile,
                        ),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFF2E8EA),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.20),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: profile.imagePath != null
                                ? Container(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    child: const Icon(Icons.person, color: AppColors.primary, size: 28),
                                  ) // Simulated image load since we use mock path
                                : const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // ── Weather Card ───────────────────────────────────
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: WeatherCard(
                    temperature: '24°C',
                    condition: 'Mostly Sunny',
                    tip: 'Perfect day for a light top!',
                    weatherIcon: Icons.wb_sunny_rounded,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // ── Quick Actions title ────────────────────────────
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // ── 2×2 Quick Actions grid ─────────────────────────
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.35,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final action = _actions[i];
                      return QuickActionCard(
                        icon: action.icon,
                        title: action.title,
                        subtitle: action.subtitle,
                        onTap: () => Navigator.pushNamed(
                          context,
                          action.route,
                        ),
                      );
                    },
                    childCount: _actions.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // ── Today's Suggestion title ───────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Today's Suggestion",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1C1C1C),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.outfit,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'See all',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // ── Horizontal clothing carousel ───────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 195,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _suggestions.length,
                    itemBuilder: (context, i) {
                      final s = _suggestions[i];
                      return SuggestionCard(
                        name: s.name,
                        category: s.category,
                        imagePath: s.imagePath,
                        emoji: s.emoji,
                      );
                    },
                  ),
                ),
              ),

              // ── Bottom padding ─────────────────────────────────
              const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          ),
        ),
      ),

      // ── Bottom Navigation Bar ──────────────────────────────────
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Data models
// ─────────────────────────────────────────────────────────────────

class _QuickAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });
}

class _SuggestionItem {
  final String name;
  final String category;
  final String? imagePath;
  final String? emoji;
  const _SuggestionItem({
    required this.name,
    required this.category,
    this.imagePath,
    this.emoji,
  });
}
