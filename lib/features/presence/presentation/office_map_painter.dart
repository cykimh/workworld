import 'package:flutter/material.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/features/space/domain/space_entity.dart';

/// 오피스 맵 위에 구역(Zone)을 그리는 CustomPainter.
/// Zone은 격자 셀 단위로 정의되어 있으므로 [grid]로 픽셀 좌표로 변환한다.
class ZoneLabelPainter extends CustomPainter {
  const ZoneLabelPainter({required this.zones, required this.grid});

  final List<SpaceZone> zones;
  final GridConfig grid;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / grid.cols;
    final cellH = size.height / grid.rows;

    for (final zone in zones) {
      final rect = Rect.fromLTWH(
        zone.colStart * cellW,
        zone.rowStart * cellH,
        zone.colSpan * cellW,
        zone.rowSpan * cellH,
      );
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));

      final fillColor = Color(zone.effectiveColor);
      canvas.drawRRect(rrect, Paint()..color = fillColor);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = AppColors.onSurfaceVariant.withAlpha(80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // 구역 레이블 (좌상단)
      final textPainter = TextPainter(
        text: TextSpan(
          text: zone.label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.onBackground,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width - 12);

      textPainter.paint(
        canvas,
        Offset(rect.left + 6, rect.top + 4),
      );
    }
  }

  @override
  bool shouldRepaint(ZoneLabelPainter old) =>
      old.zones != zones || old.grid != grid;
}
