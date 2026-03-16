import 'package:flutter/material.dart';

/// Holds all user body & style preference data.
class UserProfile {
  final String       name;
  final String?      imagePath;       // local file path for profile photo
  final double       height;          // cm
  final double       weight;          // kg
  final String       skinTone;
  final String       bodyType;
  final List<String> favoriteColors;
  final List<String> occasions;
  final String       stylePersonality;

  const UserProfile({
    this.name             = 'Sarah',
    this.imagePath,
    this.height           = 170,
    this.weight           = 65,
    this.skinTone         = 'Medium',
    this.bodyType         = 'Regular',
    this.favoriteColors   = const ['Black', 'Navy', 'Beige'],
    this.occasions        = const ['Casual'],
    this.stylePersonality = 'Classic',
  });

  UserProfile copyWith({
    String?       name,
    String?       imagePath,
    bool          clearImage = false,
    double?       height,
    double?       weight,
    String?       skinTone,
    String?       bodyType,
    List<String>? favoriteColors,
    List<String>? occasions,
    String?       stylePersonality,
  }) {
    return UserProfile(
      name:             name             ?? this.name,
      imagePath:        clearImage ? null : (imagePath ?? this.imagePath),
      height:           height           ?? this.height,
      weight:           weight           ?? this.weight,
      skinTone:         skinTone         ?? this.skinTone,
      bodyType:         bodyType         ?? this.bodyType,
      favoriteColors:   favoriteColors   ?? this.favoriteColors,
      occasions:        occasions        ?? this.occasions,
      stylePersonality: stylePersonality ?? this.stylePersonality,
    );
  }

  // ── Skin tone options ──────────────────────────────────────
  static const List<String> skinTones = [
    'Fair', 'Light', 'Medium', 'Olive', 'Tan', 'Brown', 'Dark',
  ];

  // ── Body type options ──────────────────────────────────────
  static const List<String> bodyTypeOptions = [
    'Slim', 'Athletic', 'Regular', 'Muscular', 'Plus Size',
  ];

  // ── Favourite colour swatches ──────────────────────────────
  static const List<AppColorSwatch> colorSwatches = [
    AppColorSwatch(name: 'Black',   color: Color(0xFF2C2C2C)),
    AppColorSwatch(name: 'White',   color: Color(0xFFF5F5F0), hasBorder: true),
    AppColorSwatch(name: 'Navy',    color: Color(0xFF2C3E6B)),
    AppColorSwatch(name: 'Burgundy',color: Color(0xFF8B2635)),
    AppColorSwatch(name: 'Beige',   color: Color(0xFFE8DCC8), hasBorder: true),
    AppColorSwatch(name: 'Olive',   color: Color(0xFF6B7C45)),
    AppColorSwatch(name: 'Blush',   color: Color(0xFFF4A7B3)),
    AppColorSwatch(name: 'Teal',    color: Color(0xFF2A8C7E)),
  ];

  // ── Occasion options ───────────────────────────────────────
  static const List<String> occasionOptions = [
    'Casual', 'Business', 'Formal', 'Sport', 'Evening',
  ];

  // ── Style personality options ──────────────────────────────
  static const List<String> styleOptions = [
    'Classic', 'Streetwear', 'Minimalist', 'Bohemian', 'Sporty',
  ];
}

/// Simple value object holding a swatch name + its display colour.
class AppColorSwatch {
  final String name;
  final Color  color;
  final bool   hasBorder;   // light swatches need a border to be visible
  const AppColorSwatch({
    required this.name,
    required this.color,
    this.hasBorder = false,
  });
}
