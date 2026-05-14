import 'package:flutter/material.dart';
import 'package:workworld/features/character/domain/character_config.dart';

/// 캐릭터를 렌더링하는 재사용 위젯.
/// [size]에 따라 비율 유지하여 스케일 조정.
/// [label]이 있으면 이름 말풍선 표시.
/// [statusEmoji]가 있으면 캐릭터 상단에 상태 이모지 표시.
class CharacterWidget extends StatelessWidget {
  const CharacterWidget({
    super.key,
    required this.config,
    this.size = 48,
    this.label,
    this.statusEmoji,
    this.isOffline = false,
  });

  final CharacterConfig config;
  final double size;
  final String? label;
  final String? statusEmoji;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isOffline ? 0.4 : 1.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (statusEmoji != null)
            Text(statusEmoji!, style: TextStyle(fontSize: size * 0.3)),
          _CharacterBody(config: config, size: size),
          if (label != null) ...[
            const SizedBox(height: 2),
            _NicknameBubble(label: label!),
          ],
        ],
      ),
    );
  }
}

class _CharacterBody extends StatelessWidget {
  const _CharacterBody({required this.config, required this.size});

  final CharacterConfig config;
  final double size;

  @override
  Widget build(BuildContext context) {
    // MVP: 단순한 색상 기반 원형 캐릭터.
    // 추후 스프라이트 시트 또는 SVG로 교체 예정.
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SimpleCharacterPainter(config: config),
      ),
    );
  }
}

class _SimpleCharacterPainter extends CustomPainter {
  const _SimpleCharacterPainter({required this.config});

  final CharacterConfig config;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 몸통
    final bodyPaint = Paint()..color = config.outfitColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, h * 0.55, w * 0.6, h * 0.4),
        Radius.circular(w * 0.1),
      ),
      bodyPaint,
    );

    // 얼굴
    final facePaint = Paint()..color = config.skinColor;
    canvas.drawCircle(Offset(w / 2, h * 0.35), w * 0.28, facePaint);

    // 머리카락
    final hairPaint = Paint()..color = config.hairColor;
    canvas.drawCircle(Offset(w / 2, h * 0.24), w * 0.25, hairPaint);
  }

  @override
  bool shouldRepaint(_SimpleCharacterPainter old) =>
      old.config != config;
}

class _NicknameBubble extends StatelessWidget {
  const _NicknameBubble({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(153),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
