class SpaceEntity {
  const SpaceEntity({
    required this.id,
    required this.name,
    required this.adminUid,
    required this.inviteCode,
    this.mapImageUrl,
    this.zones = const [],
    this.grid = GridConfig.defaults,
    this.workHours = WorkHours.defaults,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String adminUid;
  final String inviteCode;
  final String? mapImageUrl;
  final List<SpaceZone> zones;
  final GridConfig grid;
  final WorkHours workHours;
  final DateTime createdAt;

  SpaceEntity copyWith({
    String? name,
    String? mapImageUrl,
    List<SpaceZone>? zones,
    GridConfig? grid,
    WorkHours? workHours,
  }) =>
      SpaceEntity(
        id: id,
        name: name ?? this.name,
        adminUid: adminUid,
        inviteCode: inviteCode,
        mapImageUrl: mapImageUrl ?? this.mapImageUrl,
        zones: zones ?? this.zones,
        grid: grid ?? this.grid,
        workHours: workHours ?? this.workHours,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'adminUid': adminUid,
        'inviteCode': inviteCode,
        'mapImageUrl': mapImageUrl,
        'zones': zones.map((z) => z.toMap()).toList(),
        'grid': grid.toMap(),
        'workHours': workHours.toMap(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory SpaceEntity.fromMap(Map<String, dynamic> map) => SpaceEntity(
        id: map['id'] as String,
        name: map['name'] as String,
        adminUid: map['adminUid'] as String,
        inviteCode: map['inviteCode'] as String,
        mapImageUrl: map['mapImageUrl'] as String?,
        zones: (map['zones'] as List? ?? [])
            .map((z) => SpaceZone.fromMap(z as Map<String, dynamic>))
            .toList(),
        grid: map['grid'] != null
            ? GridConfig.fromMap(map['grid'] as Map<String, dynamic>)
            : GridConfig.defaults,
        workHours: map['workHours'] != null
            ? WorkHours.fromMap(map['workHours'] as Map<String, dynamic>)
            : WorkHours.defaults,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}

/// 구역 타입. 각 타입은 기본 라벨과 기본 색상(ARGB int)을 가진다.
/// 어드민은 [SpaceZone.colorOverride]로 색상을 덮어쓸 수 있다.
enum ZoneType {
  meetingRoom('회의실', 0xFFFFE2CC),
  mySeat('내자리', 0xFFD8D2F5),
  pantry('탕비실', 0xFFCFEBD9),
  smoking('흡연실', 0xFFE0E0E0),
  lounge('라운지', 0xFFFFF3B0),
  custom('커스텀', 0xFFEDEDED);

  const ZoneType(this.defaultLabel, this.defaultColor);
  final String defaultLabel;
  final int defaultColor;

  static ZoneType fromName(String? name) =>
      ZoneType.values.firstWhere((t) => t.name == name,
          orElse: () => ZoneType.custom);
}

/// 오피스 맵 위 구역. 위치/크기는 격자 셀 단위(정수)로 저장된다.
/// 픽셀로의 변환은 [GridConfig]를 통해 렌더 시 수행.
class SpaceZone {
  const SpaceZone({
    required this.id,
    required this.label,
    required this.type,
    required this.colStart,
    required this.rowStart,
    required this.colSpan,
    required this.rowSpan,
    this.colorOverride,
  });

  final String id;
  final String label;
  final ZoneType type;
  final int colStart;
  final int rowStart;
  final int colSpan;
  final int rowSpan;

  /// 어드민이 타입 기본색을 덮어쓰고 싶을 때 ARGB int를 지정.
  final int? colorOverride;

  /// 실제 렌더에 쓰이는 색상 (override 우선, 없으면 타입 기본색).
  int get effectiveColor => colorOverride ?? type.defaultColor;

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'type': type.name,
        'colStart': colStart,
        'rowStart': rowStart,
        'colSpan': colSpan,
        'rowSpan': rowSpan,
        if (colorOverride != null) 'colorOverride': colorOverride,
      };

  factory SpaceZone.fromMap(Map<String, dynamic> map) => SpaceZone(
        id: map['id'] as String,
        label: map['label'] as String,
        type: ZoneType.fromName(map['type'] as String?),
        colStart: (map['colStart'] as num).toInt(),
        rowStart: (map['rowStart'] as num).toInt(),
        colSpan: (map['colSpan'] as num).toInt(),
        rowSpan: (map['rowSpan'] as num).toInt(),
        colorOverride: (map['colorOverride'] as num?)?.toInt(),
      );
}

/// 오피스 맵 격자 설정. 어드민이 행/열/셀 픽셀 크기를 조정.
/// 캐릭터는 셀 중앙으로 스냅된다.
class GridConfig {
  const GridConfig({
    required this.enabled,
    required this.rows,
    required this.cols,
    required this.cellPx,
  });

  final bool enabled;
  final int rows;
  final int cols;
  final double cellPx;

  static const defaults = GridConfig(
    enabled: true,
    rows: 10,
    cols: 15,
    cellPx: 60,
  );

  GridConfig copyWith({
    bool? enabled,
    int? rows,
    int? cols,
    double? cellPx,
  }) =>
      GridConfig(
        enabled: enabled ?? this.enabled,
        rows: rows ?? this.rows,
        cols: cols ?? this.cols,
        cellPx: cellPx ?? this.cellPx,
      );

  Map<String, dynamic> toMap() => {
        'enabled': enabled,
        'rows': rows,
        'cols': cols,
        'cellPx': cellPx,
      };

  factory GridConfig.fromMap(Map<String, dynamic> map) => GridConfig(
        enabled: map['enabled'] as bool? ?? true,
        rows: (map['rows'] as num?)?.toInt() ?? 10,
        cols: (map['cols'] as num?)?.toInt() ?? 15,
        cellPx: (map['cellPx'] as num?)?.toDouble() ?? 60,
      );
}

/// 스페이스의 업무시간 설정. 원형 시계 위젯이 이 값을 시각화한다.
/// 시각은 0~23시, 분은 0~59분.
class WorkHours {
  const WorkHours({
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.lunchStartHour,
    required this.lunchStartMinute,
    required this.lunchEndHour,
    required this.lunchEndMinute,
    required this.twentyFourHourDial,
  });

  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int lunchStartHour;
  final int lunchStartMinute;
  final int lunchEndHour;
  final int lunchEndMinute;

  /// false면 12시간 다이얼(아날로그 시계 형태), true면 24시간 다이얼.
  final bool twentyFourHourDial;

  static const defaults = WorkHours(
    startHour: 9,
    startMinute: 0,
    endHour: 18,
    endMinute: 0,
    lunchStartHour: 12,
    lunchStartMinute: 0,
    lunchEndHour: 13,
    lunchEndMinute: 0,
    twentyFourHourDial: false,
  );

  /// 시작 시각을 분 단위로. (e.g. 09:30 = 570)
  int get startTotalMinutes => startHour * 60 + startMinute;
  int get endTotalMinutes => endHour * 60 + endMinute;
  int get lunchStartTotalMinutes => lunchStartHour * 60 + lunchStartMinute;
  int get lunchEndTotalMinutes => lunchEndHour * 60 + lunchEndMinute;

  WorkHours copyWith({
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    int? lunchStartHour,
    int? lunchStartMinute,
    int? lunchEndHour,
    int? lunchEndMinute,
    bool? twentyFourHourDial,
  }) =>
      WorkHours(
        startHour: startHour ?? this.startHour,
        startMinute: startMinute ?? this.startMinute,
        endHour: endHour ?? this.endHour,
        endMinute: endMinute ?? this.endMinute,
        lunchStartHour: lunchStartHour ?? this.lunchStartHour,
        lunchStartMinute: lunchStartMinute ?? this.lunchStartMinute,
        lunchEndHour: lunchEndHour ?? this.lunchEndHour,
        lunchEndMinute: lunchEndMinute ?? this.lunchEndMinute,
        twentyFourHourDial: twentyFourHourDial ?? this.twentyFourHourDial,
      );

  Map<String, dynamic> toMap() => {
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
        'lunchStartHour': lunchStartHour,
        'lunchStartMinute': lunchStartMinute,
        'lunchEndHour': lunchEndHour,
        'lunchEndMinute': lunchEndMinute,
        'twentyFourHourDial': twentyFourHourDial,
      };

  factory WorkHours.fromMap(Map<String, dynamic> map) => WorkHours(
        startHour: (map['startHour'] as num?)?.toInt() ?? 9,
        startMinute: (map['startMinute'] as num?)?.toInt() ?? 0,
        endHour: (map['endHour'] as num?)?.toInt() ?? 18,
        endMinute: (map['endMinute'] as num?)?.toInt() ?? 0,
        lunchStartHour: (map['lunchStartHour'] as num?)?.toInt() ?? 12,
        lunchStartMinute:
            (map['lunchStartMinute'] as num?)?.toInt() ?? 0,
        lunchEndHour: (map['lunchEndHour'] as num?)?.toInt() ?? 13,
        lunchEndMinute: (map['lunchEndMinute'] as num?)?.toInt() ?? 0,
        twentyFourHourDial:
            map['twentyFourHourDial'] as bool? ?? false,
      );
}
