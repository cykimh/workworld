import 'package:flutter/material.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/features/character/presentation/character_widget.dart';
import 'package:workworld/features/presence/domain/member_presence.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.presence});

  final MemberPresence presence;

  Color get _statusColor => switch (presence.status) {
        MemberStatus.atDesk => AppColors.statusOnline,
        MemberStatus.away => AppColors.statusAway,
        MemberStatus.inMeeting => AppColors.statusBusy,
        MemberStatus.outOfOffice => AppColors.statusOutside,
        MemberStatus.offWork => AppColors.statusOffWork,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          // 캐릭터 미니 아이콘
          SizedBox(
            width: 40,
            height: 40,
            child: CharacterWidget(
              config: presence.characterConfig,
              size: 36,
              isOffline: !presence.isOnline,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        presence.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (presence.jobTitle != null &&
                        presence.jobTitle!.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        '· ${presence.jobTitle!}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: presence.isOnline
                            ? _statusColor
                            : AppColors.statusOffWork,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      presence.isOnline
                          ? '${presence.status.emoji} ${presence.status.label}'
                          : '오프라인',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (presence.statusMessage != null &&
                    presence.statusMessage!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    presence.statusMessage!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
