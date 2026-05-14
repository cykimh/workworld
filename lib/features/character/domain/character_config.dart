import 'package:flutter/material.dart';
import 'package:workworld/core/constants/app_colors.dart';

/// 캐릭터 외형 설정 — Firestore에 Map으로 직렬화
class CharacterConfig {
  const CharacterConfig({
    this.bodyIndex = 0,
    this.skinColorHex = 0xFFFFDBAC,
    this.hairColorHex = 0xFF2D1B00,
    this.hairStyleIndex = 0,
    this.accessoryIndex = -1, // -1 = 없음
    this.outfitColorHex = 0xFF7B9EFF,
  });

  final int bodyIndex;
  final int skinColorHex;
  final int hairColorHex;
  final int hairStyleIndex;
  final int accessoryIndex;
  final int outfitColorHex;

  Color get skinColor => Color(skinColorHex);
  Color get hairColor => Color(hairColorHex);
  Color get outfitColor => Color(outfitColorHex);

  static const defaults = CharacterConfig();

  static const List<Color> availableSkinTones = AppColors.skinTones;
  static const List<Color> availableHairColors = AppColors.hairColors;

  CharacterConfig copyWith({
    int? bodyIndex,
    int? skinColorHex,
    int? hairColorHex,
    int? hairStyleIndex,
    int? accessoryIndex,
    int? outfitColorHex,
  }) =>
      CharacterConfig(
        bodyIndex: bodyIndex ?? this.bodyIndex,
        skinColorHex: skinColorHex ?? this.skinColorHex,
        hairColorHex: hairColorHex ?? this.hairColorHex,
        hairStyleIndex: hairStyleIndex ?? this.hairStyleIndex,
        accessoryIndex: accessoryIndex ?? this.accessoryIndex,
        outfitColorHex: outfitColorHex ?? this.outfitColorHex,
      );

  Map<String, dynamic> toMap() => {
        'bodyIndex': bodyIndex,
        'skinColorHex': skinColorHex,
        'hairColorHex': hairColorHex,
        'hairStyleIndex': hairStyleIndex,
        'accessoryIndex': accessoryIndex,
        'outfitColorHex': outfitColorHex,
      };

  factory CharacterConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const CharacterConfig();
    return CharacterConfig(
      bodyIndex: map['bodyIndex'] as int? ?? 0,
      skinColorHex: map['skinColorHex'] as int? ?? 0xFFFFDBAC,
      hairColorHex: map['hairColorHex'] as int? ?? 0xFF2D1B00,
      hairStyleIndex: map['hairStyleIndex'] as int? ?? 0,
      accessoryIndex: map['accessoryIndex'] as int? ?? -1,
      outfitColorHex: map['outfitColorHex'] as int? ?? 0xFF7B9EFF,
    );
  }
}
