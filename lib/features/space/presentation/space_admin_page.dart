import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/space/domain/space_entity.dart';
import 'package:workworld/features/space/presentation/space_notifier.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';
import 'package:uuid/uuid.dart';

/// 어드민용 스페이스 설정 페이지.
/// 격자(행/열/셀크기/활성화)와 업무시간(시작/종료/점심/24h 다이얼)을 한 번에 편집한다.
class SpaceAdminPage extends ConsumerStatefulWidget {
  const SpaceAdminPage({super.key, required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<SpaceAdminPage> createState() => _SpaceAdminPageState();
}

class _SpaceAdminPageState extends ConsumerState<SpaceAdminPage> {
  GridConfig? _grid;
  WorkHours? _workHours;
  bool _isSaving = false;

  void _initFrom(SpaceEntity space) {
    _grid ??= space.grid;
    _workHours ??= space.workHours;
  }

  Future<void> _save() async {
    if (_grid == null || _workHours == null) return;
    setState(() => _isSaving = true);
    final notifier = ref.read(spaceNotifierProvider.notifier);
    final ok1 = await notifier.updateGrid(
      spaceId: widget.spaceId,
      grid: _grid!,
    );
    final ok2 = await notifier.updateWorkHours(
      spaceId: widget.spaceId,
      workHours: _workHours!,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok1 && ok2 ? '저장됐어요' : '저장 실패')),
    );
  }

  Future<void> _pickTime({
    required TimeOfDay initial,
    required void Function(TimeOfDay) onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final spaceAsync = ref.watch(spaceStreamProvider(widget.spaceId));
    final currentUid = ref.watch(currentUidProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('스페이스 관리')),
      body: spaceAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(child: Text('오류: $e')),
        data: (space) {
          if (space.adminUid != currentUid) {
            return const Center(
              child: Text('어드민만 접근할 수 있어요.'),
            );
          }
          _initFrom(space);
          final grid = _grid!;
          final wh = _workHours!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle('초대코드'),
                _InviteCodeRow(
                  inviteCode: space.inviteCode,
                  spaceId: widget.spaceId,
                ),
                const SizedBox(height: 24),
                const _SectionTitle('격자 설정'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('격자 표시 / 셀 스냅 활성화'),
                  value: grid.enabled,
                  onChanged: (v) => setState(
                    () => _grid = grid.copyWith(enabled: v),
                  ),
                ),
                _SliderRow(
                  label: '행 (${grid.rows})',
                  value: grid.rows.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  onChanged: (v) => setState(
                    () => _grid = grid.copyWith(rows: v.round()),
                  ),
                ),
                _SliderRow(
                  label: '열 (${grid.cols})',
                  value: grid.cols.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  onChanged: (v) => setState(
                    () => _grid = grid.copyWith(cols: v.round()),
                  ),
                ),
                _SliderRow(
                  label: '셀 크기 (${grid.cellPx.round()}px)',
                  value: grid.cellPx,
                  min: 20,
                  max: 120,
                  divisions: 100,
                  onChanged: (v) => setState(
                    () => _grid = grid.copyWith(cellPx: v),
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionTitle('구역'),
                _ZonesSection(
                  spaceId: widget.spaceId,
                  zones: space.zones,
                  grid: grid,
                ),
                const SizedBox(height: 24),
                const _SectionTitle('업무시간'),
                _TimeRow(
                  label: '시작',
                  time: TimeOfDay(
                    hour: wh.startHour,
                    minute: wh.startMinute,
                  ),
                  onTap: () => _pickTime(
                    initial: TimeOfDay(
                      hour: wh.startHour,
                      minute: wh.startMinute,
                    ),
                    onPicked: (t) => setState(
                      () => _workHours = wh.copyWith(
                        startHour: t.hour,
                        startMinute: t.minute,
                      ),
                    ),
                  ),
                ),
                _TimeRow(
                  label: '종료',
                  time: TimeOfDay(
                    hour: wh.endHour,
                    minute: wh.endMinute,
                  ),
                  onTap: () => _pickTime(
                    initial: TimeOfDay(
                      hour: wh.endHour,
                      minute: wh.endMinute,
                    ),
                    onPicked: (t) => setState(
                      () => _workHours = wh.copyWith(
                        endHour: t.hour,
                        endMinute: t.minute,
                      ),
                    ),
                  ),
                ),
                _TimeRow(
                  label: '점심 시작',
                  time: TimeOfDay(
                    hour: wh.lunchStartHour,
                    minute: wh.lunchStartMinute,
                  ),
                  onTap: () => _pickTime(
                    initial: TimeOfDay(
                      hour: wh.lunchStartHour,
                      minute: wh.lunchStartMinute,
                    ),
                    onPicked: (t) => setState(
                      () => _workHours = wh.copyWith(
                        lunchStartHour: t.hour,
                        lunchStartMinute: t.minute,
                      ),
                    ),
                  ),
                ),
                _TimeRow(
                  label: '점심 종료',
                  time: TimeOfDay(
                    hour: wh.lunchEndHour,
                    minute: wh.lunchEndMinute,
                  ),
                  onTap: () => _pickTime(
                    initial: TimeOfDay(
                      hour: wh.lunchEndHour,
                      minute: wh.lunchEndMinute,
                    ),
                    onPicked: (t) => setState(
                      () => _workHours = wh.copyWith(
                        lunchEndHour: t.hour,
                        lunchEndMinute: t.minute,
                      ),
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('24시간 다이얼'),
                  subtitle: const Text('Off면 12시간 다이얼 (아날로그 시계)'),
                  value: wh.twentyFourHourDial,
                  onChanged: (v) => setState(
                    () => _workHours =
                        wh.copyWith(twentyFourHourDial: v),
                  ),
                ),
                const SizedBox(height: 24),
                WorkworldButton(
                  label: AppStrings.save,
                  isLoading: _isSaving,
                  onPressed: _save,
                  width: double.infinity,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InviteCodeRow extends ConsumerWidget {
  const _InviteCodeRow({required this.inviteCode, required this.spaceId});

  final String inviteCode;
  final String spaceId;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: inviteCode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('초대코드를 복사했어요')),
    );
  }

  Future<void> _rotate(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('초대코드 재발급'),
        content: const Text('재발급하면 기존 코드는 무효화됩니다. 계속할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('재발급'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final code =
        await ref.read(spaceNotifierProvider.notifier).rotateInviteCode(spaceId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(code != null ? '새 초대코드: $code' : '재발급 실패')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: SelectableText(
              inviteCode,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: 4,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: '복사',
            onPressed: () => _copy(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '재발급',
            onPressed: () => _rotate(context, ref),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  String get _formatted =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(
        _formatted,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _ZonesSection extends ConsumerWidget {
  const _ZonesSection({
    required this.spaceId,
    required this.zones,
    required this.grid,
  });

  final String spaceId;
  final List<SpaceZone> zones;
  final GridConfig grid;

  Future<void> _save(WidgetRef ref, List<SpaceZone> next) async {
    await ref
        .read(spaceNotifierProvider.notifier)
        .updateZones(spaceId: spaceId, zones: next);
  }

  Future<void> _addOrEdit(
    BuildContext context,
    WidgetRef ref,
    SpaceZone? initial,
  ) async {
    final result = await showDialog<SpaceZone>(
      context: context,
      builder: (_) => _ZoneDialog(initial: initial, grid: grid),
    );
    if (result == null) return;
    final next = [...zones];
    final idx = next.indexWhere((z) => z.id == result.id);
    if (idx >= 0) {
      next[idx] = result;
    } else {
      next.add(result);
    }
    await _save(ref, next);
  }

  Future<void> _delete(WidgetRef ref, String id) async {
    final next = zones.where((z) => z.id != id).toList();
    await _save(ref, next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (zones.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '아직 구역이 없습니다. "구역 추가"로 회의실/내자리/탕비실 등을 만들어 보세요.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        for (final z in zones)
          _ZoneTile(
            zone: z,
            onEdit: () => _addOrEdit(context, ref, z),
            onDelete: () => _delete(ref, z.id),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('구역 추가'),
            onPressed: () => _addOrEdit(context, ref, null),
          ),
        ),
      ],
    );
  }
}

class _ZoneTile extends StatelessWidget {
  const _ZoneTile({
    required this.zone,
    required this.onEdit,
    required this.onDelete,
  });

  final SpaceZone zone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Color(zone.effectiveColor),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.onSurfaceVariant.withAlpha(80),
            ),
          ),
        ),
        title: Text(
          zone.label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${zone.type.defaultLabel} · '
          '(${zone.colStart},${zone.rowStart}) '
          '${zone.colSpan}×${zone.rowSpan}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  size: 20, color: Colors.redAccent),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoneDialog extends StatefulWidget {
  const _ZoneDialog({required this.initial, required this.grid});

  final SpaceZone? initial;
  final GridConfig grid;

  @override
  State<_ZoneDialog> createState() => _ZoneDialogState();
}

class _ZoneDialogState extends State<_ZoneDialog> {
  late ZoneType _type;
  late TextEditingController _labelCtrl;
  late int _colStart;
  late int _rowStart;
  late int _colSpan;
  late int _rowSpan;

  @override
  void initState() {
    super.initState();
    final z = widget.initial;
    _type = z?.type ?? ZoneType.meetingRoom;
    _labelCtrl = TextEditingController(text: z?.label ?? _type.defaultLabel);
    _colStart = z?.colStart ?? 0;
    _rowStart = z?.rowStart ?? 0;
    _colSpan = z?.colSpan ?? 2;
    _rowSpan = z?.rowSpan ?? 2;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  int get _maxCol => widget.grid.cols;
  int get _maxRow => widget.grid.rows;

  void _onTypeChanged(ZoneType t) {
    setState(() {
      // 라벨이 직전 타입 기본값이거나 비어있으면 새 타입 기본 라벨로 자동 치환.
      final prev = _type.defaultLabel;
      if (_labelCtrl.text.isEmpty || _labelCtrl.text == prev) {
        _labelCtrl.text = t.defaultLabel;
      }
      _type = t;
    });
  }

  bool get _isValid {
    if (_labelCtrl.text.trim().isEmpty) return false;
    if (_colSpan < 1 || _rowSpan < 1) return false;
    if (_colStart < 0 || _rowStart < 0) return false;
    if (_colStart + _colSpan > _maxCol) return false;
    if (_rowStart + _rowSpan > _maxRow) return false;
    return true;
  }

  void _submit() {
    final z = SpaceZone(
      id: widget.initial?.id ?? const Uuid().v4(),
      label: _labelCtrl.text.trim(),
      type: _type,
      colStart: _colStart,
      rowStart: _rowStart,
      colSpan: _colSpan,
      rowSpan: _rowSpan,
      colorOverride: widget.initial?.colorOverride,
    );
    Navigator.pop(context, z);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? '구역 추가' : '구역 편집'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ZoneType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: '타입'),
              items: ZoneType.values
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Row(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Color(t.defaultColor),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            Text(t.defaultLabel),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) _onTypeChanged(v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelCtrl,
              decoration: const InputDecoration(labelText: '라벨'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text('위치 (격자 $_maxCol×$_maxRow 기준)',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                )),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: _IntField(
                  label: '시작 열',
                  value: _colStart,
                  min: 0,
                  max: _maxCol - 1,
                  onChanged: (v) => setState(() => _colStart = v),
                )),
                const SizedBox(width: 8),
                Expanded(
                    child: _IntField(
                  label: '시작 행',
                  value: _rowStart,
                  min: 0,
                  max: _maxRow - 1,
                  onChanged: (v) => setState(() => _rowStart = v),
                )),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: _IntField(
                  label: '가로 칸',
                  value: _colSpan,
                  min: 1,
                  max: _maxCol - _colStart,
                  onChanged: (v) => setState(() => _colSpan = v),
                )),
                const SizedBox(width: 8),
                Expanded(
                    child: _IntField(
                  label: '세로 칸',
                  value: _rowSpan,
                  min: 1,
                  max: _maxRow - _rowStart,
                  onChanged: (v) => setState(() => _rowSpan = v),
                )),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: _isValid ? _submit : null,
          child: const Text('저장'),
        ),
      ],
    );
  }
}

class _IntField extends StatelessWidget {
  const _IntField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: TextEditingController(text: value.toString())
        ..selection = TextSelection.collapsed(offset: value.toString().length),
      decoration: InputDecoration(
        labelText: label,
        helperText: 'min $min · max $max',
        isDense: true,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (s) {
        final n = int.tryParse(s);
        if (n == null) return;
        onChanged(n.clamp(min, max));
      },
    );
  }
}
