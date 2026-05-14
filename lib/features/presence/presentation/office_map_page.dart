import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/presence/presentation/grid_overlay_painter.dart';
import 'package:workworld/features/presence/presentation/member_character_layer.dart';
import 'package:workworld/features/presence/presentation/office_map_painter.dart';
import 'package:workworld/features/presence/presentation/presence_notifier.dart';
import 'package:workworld/features/presence/presentation/status_sheet.dart';
import 'package:workworld/features/presence/presentation/work_hours_clock.dart';
import 'package:workworld/features/space/domain/space_entity.dart';
import 'package:workworld/features/space/domain/zone_geometry.dart';
import 'package:workworld/features/space/domain/zone_status_mapping.dart';
import 'package:workworld/features/space/presentation/space_notifier.dart';
import 'package:workworld/features/team/presentation/team_list_page.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';

class OfficeMapPage extends ConsumerStatefulWidget {
  const OfficeMapPage({super.key, required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<OfficeMapPage> createState() => _OfficeMapPageState();
}

class _OfficeMapPageState extends ConsumerState<OfficeMapPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initPresence();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setOffline();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      ref
          .read(presenceNotifierProvider.notifier)
          .setOffline(widget.spaceId, uid);
    } else if (state == AppLifecycleState.resumed) {
      ref
          .read(presenceNotifierProvider.notifier)
          .setOnline(widget.spaceId, uid);
    }
  }

  Future<void> _initPresence() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    await ref
        .read(presenceNotifierProvider.notifier)
        .setOnline(widget.spaceId, uid);
  }

  Future<void> _setOffline() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    await ref
        .read(presenceNotifierProvider.notifier)
        .setOffline(widget.spaceId, uid);
  }

  void _showStatusSheet(MemberPresence? myPresence) {
    if (myPresence == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatusSheet(
        spaceId: widget.spaceId,
        uid: myPresence.uid,
        currentStatus: myPresence.status,
        currentMessage: myPresence.statusMessage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUidProvider);
    final membersAsync =
        ref.watch(membersPresenceProvider(widget.spaceId));
    final spaceAsync = ref.watch(spaceStreamProvider(widget.spaceId));
    final isAdmin = spaceAsync.valueOrNull?.adminUid == uid && uid != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(spaceAsync.valueOrNull?.name ?? '사이'),
        actions: [
          // 상태 변경 버튼
          membersAsync.whenOrNull(
                data: (members) {
                  final my = members
                      .where((m) => m.uid == uid)
                      .firstOrNull;
                  return TextButton.icon(
                    onPressed: () => _showStatusSheet(my),
                    icon: Text(my?.status.emoji ?? '💻'),
                    label: Text(
                      my?.status.label ?? '재자리',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                },
              ) ??
              const SizedBox.shrink(),
          // 어드민 설정 (어드민만 표시)
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: '스페이스 관리',
              onPressed: () =>
                  context.push('/space/${widget.spaceId}/admin'),
            ),
          // 내 프로필
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/profile'),
          ),
          // 팀원 목록 토글
          IconButton(
            icon: const Icon(Icons.people_outline),
            onPressed: () {
              Scaffold.of(context).openEndDrawer();
            },
          ),
        ],
      ),
      endDrawer: TeamListDrawer(spaceId: widget.spaceId),
      body: Column(
        children: [
          _ClockHeader(spaceId: widget.spaceId),
          Expanded(
            child: membersAsync.when(
              loading: () => const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (e, _) => Center(child: Text('오류: $e')),
              data: (members) => _buildMap(members, uid),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(List<MemberPresence> members, String? uid) {
    final spaceAsync = ref.watch(spaceStreamProvider(widget.spaceId));
    final grid = spaceAsync.valueOrNull?.grid ?? GridConfig.defaults;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 정사각형 셀 letterbox. 사용가능 공간에 격자 비율로 맞춤.
        final cellSize = math.min(
          constraints.maxWidth / grid.cols,
          constraints.maxHeight / grid.rows,
        );
        final mapW = cellSize * grid.cols;
        final mapH = cellSize * grid.rows;
        return Center(
          child: SizedBox(
            width: mapW,
            height: mapH,
            child: _MapContent(
              spaceId: widget.spaceId,
              members: members,
              currentUid: uid ?? '',
              cellSize: cellSize,
              grid: grid,
              onCharacterMoved: (col, row, zoneId) {
                if (uid == null) return;
                // zoneId에 해당하는 zone을 찾아 status 자동 매핑.
                final zones = spaceAsync.valueOrNull?.zones ??
                    const <SpaceZone>[];
                MemberStatus? newStatus;
                if (zoneId != null) {
                  for (final z in zones) {
                    if (z.id == zoneId) {
                      newStatus = z.type.matchingStatus;
                      break;
                    }
                  }
                } else {
                  newStatus = MemberStatus.atDesk;
                }
                ref.read(presenceNotifierProvider.notifier).moveTo(
                      spaceId: widget.spaceId,
                      uid: uid,
                      col: col,
                      row: row,
                      currentZoneId: zoneId,
                      newStatus: newStatus,
                    );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ClockHeader extends ConsumerWidget {
  const _ClockHeader({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaceAsync = ref.watch(spaceStreamProvider(spaceId));
    final space = spaceAsync.valueOrNull;
    if (space == null) {
      return const SizedBox(height: 134);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: WorkHoursClock(hours: space.workHours, size: 110),
      ),
    );
  }
}

class _MapContent extends ConsumerStatefulWidget {
  const _MapContent({
    required this.spaceId,
    required this.members,
    required this.currentUid,
    required this.cellSize,
    required this.grid,
    required this.onCharacterMoved,
  });

  final String spaceId;
  final List<MemberPresence> members;
  final String currentUid;
  final double cellSize;
  final GridConfig grid;
  final void Function(int col, int row, String? zoneId) onCharacterMoved;

  @override
  ConsumerState<_MapContent> createState() => _MapContentState();
}

class _MapContentState extends ConsumerState<_MapContent> {
  // 본인 캐릭터의 옵티미스틱 좌표. 탭/드래그 즉시 setState로 갱신해서
  // Firestore round-trip을 기다리지 않고 화면에 반영한다.
  int? _myOptCol;
  int? _myOptRow;

  void _moveMe(int col, int row, String? zoneId) {
    setState(() {
      _myOptCol = col;
      _myOptRow = row;
    });
    widget.onCharacterMoved(col, row, zoneId);
  }

  @override
  Widget build(BuildContext context) {
    final spaceAsync = ref.watch(spaceStreamProvider(widget.spaceId));
    final space = spaceAsync.valueOrNull;
    final zones = space?.zones ?? const <SpaceZone>[];
    final mapW = widget.cellSize * widget.grid.cols;
    final mapH = widget.cellSize * widget.grid.rows;

    // 본인 좌표를 옵티미스틱 값으로 치환한 멤버 리스트.
    final adjusted = widget.members.map((m) {
      if (m.uid == widget.currentUid &&
          _myOptCol != null &&
          _myOptRow != null) {
        return m.copyWith(col: _myOptCol!, row: _myOptRow!);
      }
      return m;
    }).toList();

    return Stack(
      children: [
        // 1. 맵 배경 (이미지 or 기본 배경)
        _MapBackground(
          imageUrl: space?.mapImageUrl,
          width: mapW,
          height: mapH,
        ),
        // 2. 구역 레이블 오버레이
        if (zones.isNotEmpty)
          CustomPaint(
            size: Size(mapW, mapH),
            painter: ZoneLabelPainter(zones: zones, grid: widget.grid),
          ),
        // 3. 격자 오버레이
        if (widget.grid.enabled)
          CustomPaint(
            size: Size(mapW, mapH),
            painter: GridOverlayPainter(grid: widget.grid),
          ),
        // 4. 셀 탭 핸들러 (캐릭터 레이어보다 아래)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapDown: (d) {
              if (widget.currentUid.isEmpty) return;
              final col = (d.localPosition.dx / widget.cellSize)
                  .floor()
                  .clamp(0, widget.grid.cols - 1);
              final row = (d.localPosition.dy / widget.cellSize)
                  .floor()
                  .clamp(0, widget.grid.rows - 1);
              final zoneId = zoneAt(col, row, zones);
              _moveMe(col, row, zoneId);
            },
          ),
        ),
        // 5. 캐릭터 레이어
        MemberCharacterLayer(
          members: adjusted,
          cellSize: widget.cellSize,
          grid: widget.grid,
          currentUid: widget.currentUid,
          zones: zones,
          onDragEnd: _moveMe,
        ),
      ],
    );
  }
}

class _MapBackground extends StatelessWidget {
  const _MapBackground({
    this.imageUrl,
    required this.width,
    required this.height,
  });

  final String? imageUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder: (_, __) => const ColoredBox(
          color: AppColors.surfaceVariant,
        ),
        errorWidget: (_, __, ___) => _DefaultMapBackground(
          width: width,
          height: height,
        ),
      );
    }
    return _DefaultMapBackground(width: width, height: height);
  }
}

/// 맵 이미지가 없을 때 보여주는 샘플 오피스 레이아웃.
/// Storage 활성화 + 어드민 업로드 전까지 placeholder 역할.
class _DefaultMapBackground extends StatelessWidget {
  const _DefaultMapBackground({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _SampleOfficePainter(),
    );
  }
}

class _SampleOfficePainter extends CustomPainter {
  static const _deskColor = Color(0xFFD8D2F5);
  static const _roomColor = Color(0xFFFFE2CC);
  static const _loungeColor = Color(0xFFCFEBD9);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = AppColors.surfaceVariant;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = AppColors.primary.withAlpha(20)
      ..strokeWidth = 1;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final w = size.width;
    final h = size.height;

    _drawArea(canvas, Rect.fromLTWH(w * 0.04, h * 0.06, w * 0.34, h * 0.30),
        _roomColor, '회의실 A');
    _drawArea(canvas, Rect.fromLTWH(w * 0.62, h * 0.06, w * 0.34, h * 0.20),
        _roomColor, '회의실 B');
    _drawArea(canvas, Rect.fromLTWH(w * 0.62, h * 0.32, w * 0.34, h * 0.18),
        _loungeColor, '라운지');
    _drawArea(canvas, Rect.fromLTWH(w * 0.04, h * 0.72, w * 0.30, h * 0.22),
        _loungeColor, '탕비실');

    final deskBlock = Rect.fromLTWH(w * 0.06, h * 0.42, w * 0.50, h * 0.24);
    _drawArea(canvas, deskBlock, _deskColor.withAlpha(80), '');
    _drawDeskGrid(canvas, deskBlock, rows: 2, cols: 4);

    final deskBlock2 = Rect.fromLTWH(w * 0.40, h * 0.72, w * 0.55, h * 0.22);
    _drawArea(canvas, deskBlock2, _deskColor.withAlpha(80), '');
    _drawDeskGrid(canvas, deskBlock2, rows: 2, cols: 5);
  }

  void _drawArea(Canvas canvas, Rect rect, Color fill, String label) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(rrect, Paint()..color = fill);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = AppColors.onSurfaceVariant.withAlpha(60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    if (label.isEmpty) return;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.onBackground,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width - 12);
    tp.paint(canvas, Offset(rect.left + 8, rect.top + 6));
  }

  void _drawDeskGrid(
    Canvas canvas,
    Rect block, {
    required int rows,
    required int cols,
  }) {
    const padding = 6.0;
    final cellW = (block.width - padding * (cols + 1)) / cols;
    final cellH = (block.height - padding * (rows + 1)) / rows;
    final paint = Paint()..color = _deskColor;
    final stroke = Paint()
      ..color = AppColors.onSurfaceVariant.withAlpha(70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(
          block.left + padding + c * (cellW + padding),
          block.top + padding + r * (cellH + padding),
          cellW,
          cellH,
        );
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(4));
        canvas.drawRRect(rr, paint);
        canvas.drawRRect(rr, stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_SampleOfficePainter old) => false;
}
