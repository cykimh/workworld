import 'package:flutter/material.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/features/space/domain/space_entity.dart';

/// 오피스 맵 위에 격자 라인을 오버레이로 그리는 CustomPainter.
/// 셀 크기는 [size] / [GridConfig.rows|cols]로 계산된다.
class GridOverlayPainter extends CustomPainter {
  const GridOverlayPainter({required this.grid});

  final GridConfig grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (!grid.enabled) return;

    final linePaint = Paint()
      ..color = AppColors.primary.withAlpha(40)
      ..strokeWidth = 1;

    final cellW = size.width / grid.cols;
    final cellH = size.height / grid.rows;

    for (var c = 1; c < grid.cols; c++) {
      final x = cellW * c;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (var r = 1; r < grid.rows; r++) {
      final y = cellH * r;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final borderPaint = Paint()
      ..color = AppColors.primary.withAlpha(70)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Offset.zero & size, borderPaint);
  }

  @override
  bool shouldRepaint(GridOverlayPainter old) =>
      old.grid.enabled != grid.enabled ||
      old.grid.rows != grid.rows ||
      old.grid.cols != grid.cols;
}
