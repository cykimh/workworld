import 'package:flutter/material.dart';
import 'package:workworld/features/character/presentation/character_widget.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/space/domain/space_entity.dart';
import 'package:workworld/features/space/domain/zone_geometry.dart';

/// 맵 위에 모든 팀원 캐릭터를 [Positioned]/[AnimatedPositioned]로 오버레이.
///
/// 위치는 격자 셀(col, row) 정수로 저장되어 있고, 본 레이어가 [cellSize]를
/// 이용해 픽셀로 변환한다. 브라우저 리사이즈 시 부모의 LayoutBuilder가
/// cellSize를 재계산하면 left/top이 변하면서 AnimatedPositioned가 부드럽게
/// 재배치한다.
///
/// 본인 캐릭터는 드래그 가능. 드래그 중에는 픽셀 단위로 따라가다가
/// 종료 시 가장 가까운 셀로 스냅하고 [onDragEnd]에 정수 좌표를 전달.
class MemberCharacterLayer extends StatefulWidget {
  const MemberCharacterLayer({
    super.key,
    required this.members,
    required this.cellSize,
    required this.grid,
    required this.currentUid,
    required this.onDragEnd,
    this.zones = const [],
  });

  final List<MemberPresence> members;
  final double cellSize;
  final GridConfig grid;
  final String currentUid;
  final List<SpaceZone> zones;
  final void Function(int col, int row, String? zoneId) onDragEnd;

  @override
  State<MemberCharacterLayer> createState() => _MemberCharacterLayerState();
}

class _MemberCharacterLayerState extends State<MemberCharacterLayer> {
  static const _animDuration = Duration(milliseconds: 350);

  // 본인 드래그 중 임시 픽셀 좌표 (cellSize 기준). idle이면 null.
  double? _dragLeft;
  double? _dragTop;
  bool _isDragging = false;

  // 셀의 65%로 zone 박스 안에 여유 있게 들어가도록.
  double get _charSize => widget.cellSize * 0.65;
  double get _mapW => widget.cellSize * widget.grid.cols;
  double get _mapH => widget.cellSize * widget.grid.rows;

  /// 같은 셀에 있는 멤버들을 그룹화해서 인덱스를 얻는다.
  /// uid 정렬로 모든 클라이언트가 동일한 순서를 보도록 한다.
  Map<String, int> _buildStackIndex() {
    final byCell = <String, List<MemberPresence>>{};
    for (final m in widget.members) {
      byCell.putIfAbsent('${m.col},${m.row}', () => []).add(m);
    }
    final result = <String, int>{};
    for (final list in byCell.values) {
      list.sort((a, b) => a.uid.compareTo(b.uid));
      for (var i = 0; i < list.length; i++) {
        result[list[i].uid] = i;
      }
    }
    return result;
  }

  /// 셀 내 인덱스 → 캐릭터 중심 오프셋. 5명까지 다이아몬드 패턴, 그 이상은 반복.
  Offset _stackOffset(int index) {
    const dirs = [
      Offset(0, 0),
      Offset(1, 1),
      Offset(-1, 1),
      Offset(1, -1),
      Offset(-1, -1),
    ];
    final base = dirs[index % dirs.length];
    final d = widget.cellSize * 0.15;
    return Offset(base.dx * d, base.dy * d);
  }

  @override
  Widget build(BuildContext context) {
    final stackIndex = _buildStackIndex();
    return SizedBox(
      width: _mapW,
      height: _mapH,
      child: Stack(
        clipBehavior: Clip.none,
        children: widget.members
            .map((m) => _buildCharacter(m, stackIndex[m.uid] ?? 0))
            .toList(),
      ),
    );
  }

  /// 셀(col, row) → 캐릭터 좌상단 픽셀 좌표.
  /// 가로·세로 모두 셀 정중앙에 정렬. zone 박스 안에 시각적으로 들어가 보이게.
  Offset _cellToLeftTop(int col, int row) {
    final cx = col * widget.cellSize + widget.cellSize / 2;
    final cy = row * widget.cellSize + widget.cellSize / 2;
    return Offset(cx - _charSize / 2, cy - _charSize / 2);
  }

  Widget _buildCharacter(MemberPresence member, int stackIndex) {
    final isMe = member.uid == widget.currentUid;
    final useDrag = isMe && _isDragging && _dragLeft != null && _dragTop != null;

    final lt = _cellToLeftTop(member.col, member.row);
    // 본인이 드래그 중이면 손가락 그대로 추종(오프셋 적용 안 함).
    final off = useDrag ? Offset.zero : _stackOffset(stackIndex);
    final left = useDrag ? _dragLeft! : (lt.dx + off.dx);
    final top = useDrag ? _dragTop! : (lt.dy + off.dy);

    final character = CharacterWidget(
      config: member.characterConfig,
      size: _charSize,
      label: member.displayName,
      statusEmoji: member.status.emoji,
      isOffline: !member.isOnline,
    );

    if (!isMe) {
      return AnimatedPositioned(
        key: ValueKey(member.uid),
        duration: _animDuration,
        curve: Curves.easeOutCubic,
        left: left,
        top: top,
        child: character,
      );
    }

    // hit 영역을 character body 크기로 제한해야 부모 GestureDetector(빈 셀 탭)와
    // GestureArena 충돌이 발생하지 않는다. 라벨/이모지는 Stack Clip.none 덕에
    // SizedBox 밖으로 시각만 펼쳐지고 hit-test에는 안 포함됨.
    final wrapped = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {}, // arena에 tap recognizer 등록 — 짧은 탭이 pan에 가로채이지 않게
      onPanStart: (_) {
        setState(() {
          _isDragging = true;
          _dragLeft = lt.dx;
          _dragTop = lt.dy;
        });
      },
      onPanUpdate: (details) {
        setState(() {
          _dragLeft = (_dragLeft! + details.delta.dx)
              .clamp(0.0, _mapW - _charSize);
          _dragTop = (_dragTop! + details.delta.dy)
              .clamp(0.0, _mapH - _charSize);
        });
      },
      onPanEnd: (_) {
        final cx = (_dragLeft ?? lt.dx) + _charSize / 2;
        final cy = (_dragTop ?? lt.dy) + _charSize / 2;
        final col = (cx / widget.cellSize)
            .floor()
            .clamp(0, widget.grid.cols - 1);
        final row = (cy / widget.cellSize)
            .floor()
            .clamp(0, widget.grid.rows - 1);
        final zoneId = zoneAt(col, row, widget.zones);
        setState(() {
          _isDragging = false;
          _dragLeft = null;
          _dragTop = null;
        });
        widget.onDragEnd(col, row, zoneId);
      },
      child: SizedBox(
        width: _charSize,
        height: _charSize,
        child: Center(child: character),
      ),
    );

    if (_isDragging) {
      return Positioned(
        key: ValueKey(member.uid),
        left: left,
        top: top,
        child: wrapped,
      );
    }
    return AnimatedPositioned(
      key: ValueKey(member.uid),
      duration: _animDuration,
      curve: Curves.easeOutCubic,
      left: left,
      top: top,
      child: wrapped,
    );
  }
}
