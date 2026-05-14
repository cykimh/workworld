import 'package:workworld/features/character/domain/character_config.dart';

enum MemberStatus {
  atDesk,
  away,
  inMeeting,
  outOfOffice,
  offWork;

  String get label => switch (this) {
        MemberStatus.atDesk => '재자리',
        MemberStatus.away => '자리비움',
        MemberStatus.inMeeting => '회의중',
        MemberStatus.outOfOffice => '외근',
        MemberStatus.offWork => '퇴근',
      };

  String get emoji => switch (this) {
        MemberStatus.atDesk => '💻',
        MemberStatus.away => '🚶',
        MemberStatus.inMeeting => '💬',
        MemberStatus.outOfOffice => '🚗',
        MemberStatus.offWork => '🌙',
      };
}

/// 한 팀원의 실시간 presence 데이터
/// spaces/{spaceId}/members/{uid} 문서에 대응
class MemberPresence {
  const MemberPresence({
    required this.uid,
    required this.displayName,
    this.jobTitle,
    required this.characterConfig,
    required this.status,
    this.statusMessage,
    required this.col,
    required this.row,
    required this.isOnline,
    required this.lastSeen,
    this.currentZoneId,
  });

  final String uid;
  final String displayName;
  final String? jobTitle;
  final CharacterConfig characterConfig;
  final MemberStatus status;
  final String? statusMessage;

  /// 격자 열 인덱스. 0 .. GridConfig.cols-1
  final int col;
  /// 격자 행 인덱스. 0 .. GridConfig.rows-1
  final int row;

  final bool isOnline;
  final DateTime lastSeen;

  /// 캐릭터가 현재 위치한 Zone의 id. Zone 밖이면 null.
  final String? currentZoneId;

  MemberPresence copyWith({
    String? displayName,
    String? jobTitle,
    MemberStatus? status,
    String? statusMessage,
    int? col,
    int? row,
    bool? isOnline,
    CharacterConfig? characterConfig,
    String? currentZoneId,
    bool clearCurrentZoneId = false,
  }) =>
      MemberPresence(
        uid: uid,
        displayName: displayName ?? this.displayName,
        jobTitle: jobTitle ?? this.jobTitle,
        characterConfig: characterConfig ?? this.characterConfig,
        status: status ?? this.status,
        statusMessage: statusMessage ?? this.statusMessage,
        col: col ?? this.col,
        row: row ?? this.row,
        isOnline: isOnline ?? this.isOnline,
        lastSeen: lastSeen,
        currentZoneId:
            clearCurrentZoneId ? null : (currentZoneId ?? this.currentZoneId),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'jobTitle': jobTitle,
        'characterConfig': characterConfig.toMap(),
        'status': status.name,
        'statusMessage': statusMessage,
        'col': col,
        'row': row,
        'isOnline': isOnline,
        'lastSeen': lastSeen.toIso8601String(),
        'currentZoneId': currentZoneId,
      };

  factory MemberPresence.fromMap(Map<String, dynamic> map) => MemberPresence(
        uid: map['uid'] as String,
        displayName: map['displayName'] as String,
        jobTitle: map['jobTitle'] as String?,
        characterConfig: CharacterConfig.fromMap(
          map['characterConfig'] as Map<String, dynamic>?,
        ),
        status: MemberStatus.values.firstWhere(
          (s) => s.name == map['status'],
          orElse: () => MemberStatus.atDesk,
        ),
        statusMessage: map['statusMessage'] as String?,
        col: (map['col'] as num?)?.toInt() ?? 0,
        row: (map['row'] as num?)?.toInt() ?? 0,
        isOnline: map['isOnline'] as bool? ?? false,
        lastSeen: map['lastSeen'] != null
            ? DateTime.parse(map['lastSeen'] as String)
            : DateTime.now(),
        currentZoneId: map['currentZoneId'] as String?,
      );
}
