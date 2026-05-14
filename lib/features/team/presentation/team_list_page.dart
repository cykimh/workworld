import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/features/presence/presentation/presence_notifier.dart';
import 'package:workworld/features/team/presentation/member_card.dart';

/// 오피스 맵 우측 EndDrawer 팀원 목록
class TeamListDrawer extends ConsumerWidget {
  const TeamListDrawer({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersPresenceProvider(spaceId));

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                '팀원',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: membersAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                ),
                error: (e, _) =>
                    Center(child: Text('오류: $e')),
                data: (members) {
                  final online =
                      members.where((m) => m.isOnline).toList();
                  final offline =
                      members.where((m) => !m.isOnline).toList();

                  return ListView(
                    children: [
                      if (online.isNotEmpty) ...[
                        _SectionHeader(
                          title: '온라인 ${online.length}',
                        ),
                        ...online.map(
                          (m) => MemberCard(presence: m),
                        ),
                      ],
                      if (offline.isNotEmpty) ...[
                        _SectionHeader(
                          title: '오프라인 ${offline.length}',
                        ),
                        ...offline.map(
                          (m) => MemberCard(presence: m),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurfaceVariant,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
