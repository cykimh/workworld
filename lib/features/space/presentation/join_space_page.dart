import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/space/domain/space_entity.dart';
import 'package:workworld/features/space/presentation/space_notifier.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';
import 'package:workworld/shared/widgets/workworld_text_field.dart';

class JoinSpacePage extends ConsumerStatefulWidget {
  const JoinSpacePage({super.key});

  @override
  ConsumerState<JoinSpacePage> createState() => _JoinSpacePageState();
}

class _MySpacesList extends ConsumerWidget {
  const _MySpacesList({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesAsync = ref.watch(userSpacesStreamProvider(uid));
    return spacesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (spaces) {
        if (spaces.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12, left: 4),
              child: Text(
                '내 스페이스',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            for (final s in spaces)
              _SpaceCard(space: s, isAdmin: s.adminUid == uid),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class _SpaceCard extends StatelessWidget {
  const _SpaceCard({required this.space, required this.isAdmin});

  final SpaceEntity space;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.meeting_room_outlined,
            color: AppColors.primary),
        title: Text(
          space.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: isAdmin ? const Text('어드민') : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/office/${space.id}'),
      ),
    );
  }
}

class _JoinSpacePageState extends ConsumerState<JoinSpacePage> {
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spaceState = ref.watch(spaceNotifierProvider);

    ref.listen(spaceNotifierProvider, (_, next) {
      next.whenOrNull(
        data: (space) {
          if (space != null) context.go('/office/${space.id}');
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        },
      );
    });

    final uid = ref.watch(currentUidProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('스페이스')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 내 스페이스 목록 (있을 때만)
            if (uid != null) _MySpacesList(uid: uid),
            // 새로 만들기
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.add_business_outlined,
                      size: 40, color: AppColors.primary),
                  const SizedBox(height: 8),
                  const Text(
                    '팀 스페이스 만들기',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '사무실 맵을 설정하고 팀원을 초대하세요',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  WorkworldButton(
                    label: AppStrings.createSpace,
                    onPressed: () => context.push('/space/create'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('또는'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 24),
            // 초대코드 입력
            WorkworldTextField(
              label: AppStrings.inviteCode,
              controller: _codeCtrl,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 12),
            WorkworldButton(
              label: AppStrings.joinSpace,
              isLoading: spaceState.isLoading,
              variant: WorkworldButtonVariant.outlined,
              onPressed: () {
                if (uid == null) return;
                ref
                    .read(spaceNotifierProvider.notifier)
                    .joinByCode(_codeCtrl.text.trim().toUpperCase(), uid);
              },
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
