import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/features/space/domain/space_entity.dart';

/// 사무실 맵 상단에 배치되는 원형 시계.
/// 어드민이 설정한 [WorkHours]의 업무시간/점심시간을 호로 강조하고,
/// 현재 시각을 바늘과 중앙 디지털 HH:MM:SS로 표시한다. 1초마다 갱신.
class WorkHoursClock extends StatefulWidget {
  const WorkHoursClock({
    super.key,
    required this.hours,
    this.size = 80,
  });

  final WorkHours hours;
  final double size;

  @override
  State<WorkHoursClock> createState() => _WorkHoursClockState();
}

class _WorkHoursClockState extends State<WorkHoursClock> {
  Timer? _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _ClockPainter(hours: widget.hours, now: _now),
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  _ClockPainter({required this.hours, required this.now});

  final WorkHours hours;
  final DateTime now;

  // 12시가 위쪽에 오도록 -π/2 오프셋.
  static const _angleOffset = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final arcRect = Rect.fromCircle(
      center: center,
      radius: radius - 6,
    );

    // 1. 외곽 원
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = AppColors.surfaceVariant
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = AppColors.onSurfaceVariant.withAlpha(80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // 2. 업무시간 호 (먼저 그려서 점심호가 위에 덮이도록)
    _drawTimeArc(
      canvas,
      arcRect,
      hours.startTotalMinutes,
      hours.endTotalMinutes,
      AppColors.primary.withAlpha(140),
    );

    // 3. 점심시간 호
    _drawTimeArc(
      canvas,
      arcRect,
      hours.lunchStartTotalMinutes,
      hours.lunchEndTotalMinutes,
      AppColors.secondary.withAlpha(180),
    );

    // 4. 시간 마커 (틱) + 숫자 라벨
    _drawHourMarkers(canvas, center, radius);
    _drawHourNumbers(canvas, center, radius, size);

    // 5. 중앙 하단 디지털 시간 (바늘과 겹침 회피 위해 중심 살짝 아래)
    _drawDigitalTime(canvas, center, radius, size);

    // 6. 현재 시각 바늘
    final nowMinutes = now.hour * 60 + now.minute;
    final nowAngle = _minutesToAngle(nowMinutes);
    final handLen = radius - 12;
    final handEnd = Offset(
      center.dx + math.cos(nowAngle) * handLen,
      center.dy + math.sin(nowAngle) * handLen,
    );
    canvas.drawLine(
      center,
      handEnd,
      Paint()
        ..color = AppColors.onBackground
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      center,
      3,
      Paint()..color = AppColors.onBackground,
    );
  }

  /// 다이얼 외곽에 시간 숫자 라벨을 그린다.
  /// 24h 모드: 0,3,6,9,12,15,18,21 (3시간 간격, 8개)
  /// 12h 모드: 12,1,2,...,11
  void _drawHourNumbers(
    Canvas canvas,
    Offset center,
    double radius,
    Size size,
  ) {
    final fontSize = (size.shortestSide * 0.11).clamp(8.0, 14.0);
    final labelRadius = radius - 6 - 8;
    final style = TextStyle(
      fontSize: fontSize,
      color: AppColors.onBackground.withAlpha(180),
      fontWeight: FontWeight.w600,
    );

    if (hours.twentyFourHourDial) {
      const labels = [0, 3, 6, 9, 12, 15, 18, 21];
      for (final h in labels) {
        final angle = (h / 24) * math.pi * 2 + _angleOffset;
        _paintLabel(canvas, center, labelRadius, angle, h.toString(), style);
      }
    } else {
      for (var i = 0; i < 12; i++) {
        final label = i == 0 ? 12 : i;
        final angle = (i / 12) * math.pi * 2 + _angleOffset;
        _paintLabel(
            canvas, center, labelRadius, angle, label.toString(), style);
      }
    }
  }

  void _paintLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    String text,
    TextStyle style,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final pos = Offset(
      center.dx + math.cos(angle) * radius - tp.width / 2,
      center.dy + math.sin(angle) * radius - tp.height / 2,
    );
    tp.paint(canvas, pos);
  }

  /// 중심 아래쪽에 HH:MM:SS 디지털 시간을 그린다 (바늘 피벗 위에 겹치지 않도록).
  void _drawDigitalTime(
    Canvas canvas,
    Offset center,
    double radius,
    Size size,
  ) {
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');
    final digital = '$h:$m:$s';
    final fontSize = (size.shortestSide * 0.13).clamp(10.0, 22.0);
    final tp = TextPainter(
      text: TextSpan(
        text: digital,
        style: TextStyle(
          fontSize: fontSize,
          color: AppColors.onBackground,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy + radius * 0.22),
    );
  }

  void _drawTimeArc(
    Canvas canvas,
    Rect rect,
    int startMin,
    int endMin,
    Color color,
  ) {
    if (endMin <= startMin) return; // 자정 넘김은 미지원
    final startAngle = _minutesToAngle(startMin);
    final sweepAngle = _minutesToAngle(endMin) - startAngle;
    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.butt,
    );
  }

  void _drawHourMarkers(Canvas canvas, Offset center, double radius) {
    final markerPaint = Paint()
      ..color = AppColors.onSurfaceVariant.withAlpha(160)
      ..strokeWidth = 1.2;
    final tickCount = hours.twentyFourHourDial ? 24 : 12;
    final tickLen = hours.twentyFourHourDial ? 3.0 : 5.0;

    for (var i = 0; i < tickCount; i++) {
      final fraction = i / tickCount;
      final angle = fraction * math.pi * 2 + _angleOffset;
      final outer = Offset(
        center.dx + math.cos(angle) * (radius - 6),
        center.dy + math.sin(angle) * (radius - 6),
      );
      final inner = Offset(
        center.dx + math.cos(angle) * (radius - 6 - tickLen),
        center.dy + math.sin(angle) * (radius - 6 - tickLen),
      );
      canvas.drawLine(inner, outer, markerPaint);
    }
  }

  /// 분(0~1439)을 시계 다이얼 각도(rad)로 변환.
  double _minutesToAngle(int totalMinutes) {
    final dialMinutes = hours.twentyFourHourDial ? 24 * 60 : 12 * 60;
    final m = totalMinutes % dialMinutes;
    return (m / dialMinutes) * math.pi * 2 + _angleOffset;
  }

  @override
  bool shouldRepaint(_ClockPainter old) =>
      old.now.second != now.second ||
      old.now.minute != now.minute ||
      old.now.hour != now.hour ||
      old.hours.toMap().toString() != hours.toMap().toString();
}
