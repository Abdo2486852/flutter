import 'package:flutter/material.dart';

/// Clothing suggestion card — image on top, name + category below.
/// Used in the horizontal "Today's Suggestion" carousel.
class SuggestionCard extends StatelessWidget {
  final String name;
  final String category;
  final String? imagePath;
  final String? emoji;

  const SuggestionCard({
    super.key,
    required this.name,
    required this.category,
    this.imagePath,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Clothing image ──────────────────────────────────
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: SizedBox(
              height: 130,
              width: double.infinity,
              child: imagePath != null
                  ? Image.asset(
                      imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => _emojiPlaceholder(),
                    )
                  : _emojiPlaceholder(),
            ),
          ),

          // ── Name + category ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C1C),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emojiPlaceholder() {
    return Container(
      color: const Color(0xFFF5F1EC),
      alignment: Alignment.center,
      child: Text(
        emoji ?? '👕',
        style: const TextStyle(fontSize: 44),
      ),
    );
  }
}
