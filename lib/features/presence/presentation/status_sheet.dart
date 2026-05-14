import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/presence/presentation/presence_notifier.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';
import 'package:workworld/shared/widgets/workworld_text_field.dart';

/// 상태 변경 BottomSheet
class StatusSheet extends ConsumerStatefulWidget {
  const StatusSheet({
    super.key,
    required this.spaceId,
    required this.uid,
    required this.currentStatus,
    this.currentMessage,
  });

  final String spaceId;
  final String uid;
  final MemberStatus currentStatus;
  final String? currentMessage;

  @override
  ConsumerState<StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends ConsumerState<StatusSheet> {
  late MemberStatus _selected;
  final _messageCtrl = TextEditingController();
  bool _isSaving = false;

  static const _presets = MemberStatus.values;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentStatus;
    _messageCtrl.text = widget.currentMessage ?? '';
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await ref.read(presenceNotifierProvider.notifier).changeStatus(
          spaceId: widget.spaceId,
          uid: widget.uid,
          status: _selected,
          statusMessage: _messageCtrl.text.trim().isEmpty
              ? null
              : _messageCtrl.text.trim(),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 드래그 핸들
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '현재 상태',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          // 상태 프리셋
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presets.map((status) {
              final isSelected = _selected == status;
              return GestureDetector(
                onTap: () => setState(() => _selected = status),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(status.emoji),
                      const SizedBox(width: 6),
                      Text(
                        status.label,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.onPrimary
                              : AppColors.onBackground,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          WorkworldTextField(
            label: AppStrings.statusCustom,
            controller: _messageCtrl,
            maxLines: 1,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          WorkworldButton(
            label: AppStrings.save,
            isLoading: _isSaving,
            onPressed: _save,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}
