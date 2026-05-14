import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 브랜드 컬러 (파스텔톤)
  static const primary = Color(0xFF7B9EFF);
  static const secondary = Color(0xFFFFB3C1);
  static const accent = Color(0xFFFFC85A);

  // 배경/서피스
  static const background = Color(0xFFF5F3FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFEEECFF);

  // 텍스트
  static const onPrimary = Color(0xFFFFFFFF);
  static const onBackground = Color(0xFF2D2D3A);
  static const onSurfaceVariant = Color(0xFF6B6B80);

  // 상태 컬러
  static const statusOnline = Color(0xFF5BC97C);   // 재자리
  static const statusAway = Color(0xFFFFB84D);     // 자리비움
  static const statusBusy = Color(0xFFFF6B6B);     // 회의중
  static const statusOutside = Color(0xFF7B9EFF);  // 외근
  static const statusOffWork = Color(0xFFB0B0C0);  // 퇴근/오프라인

  // 캐릭터 피부톤
  static const List<Color> skinTones = [
    Color(0xFFFFDBAC),
    Color(0xFFF1C27D),
    Color(0xFFE0AC69),
    Color(0xFFC68642),
    Color(0xFF8D5524),
  ];

  // 캐릭터 머리색
  static const List<Color> hairColors = [
    Color(0xFF2D1B00),
    Color(0xFF6B3A2A),
    Color(0xFFD4A017),
    Color(0xFF1A1A2E),
    Color(0xFFFF6B9D),
    Color(0xFF4FC3F7),
  ];
}
