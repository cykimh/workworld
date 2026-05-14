import 'package:workworld/features/presence/domain/member_presence.dart';
import 'package:workworld/features/space/domain/space_entity.dart';

/// Zone 진입 시 자동으로 적용할 MemberStatus 매핑.
/// zone 밖(currentZoneId == null)인 경우 호출부에서 [MemberStatus.atDesk]를 사용.
extension ZoneTypeStatusMapping on ZoneType {
  MemberStatus get matchingStatus => switch (this) {
        ZoneType.meetingRoom => MemberStatus.inMeeting,
        ZoneType.mySeat => MemberStatus.atDesk,
        ZoneType.pantry => MemberStatus.away,
        ZoneType.smoking => MemberStatus.outOfOffice,
        ZoneType.lounge => MemberStatus.atDesk,
        ZoneType.custom => MemberStatus.atDesk,
      };
}
