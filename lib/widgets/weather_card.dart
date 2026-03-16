import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Weather summary card — pixel-perfect modern rounded card with soft shadow.
class WeatherCard extends StatelessWidget {
  final String temperature;
  final String condition;
  final String tip;
  final IconData weatherIcon;

  const WeatherCard({
    super.key,
    this.temperature = '24°C',
    this.condition = 'Mostly Sunny',
    this.tip = 'Perfect day for a light top!',
    this.weatherIcon = Icons.wb_sunny_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Sun icon circle ──────────────────────────────────
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              weatherIcon,
              color: const Color(0xFFFFA726),
              size: 30,
            ),
          ),
          const SizedBox(width: 16),

          // ── Text content ────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Temperature large
                Text(
                  temperature,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C1C1C),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                // Condition
                Text(
                  condition,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF555555),
                  ),
                ),
                const SizedBox(height: 4),
                // Tip
                Text(
                  tip,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
