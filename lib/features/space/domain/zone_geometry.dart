import 'package:workworld/features/space/domain/space_entity.dart';

/// 셀 좌표 (col, row)가 어떤 Zone에 속하는지 찾는다. 없으면 null.
/// Zone은 colStart/rowStart/colSpan/rowSpan 모두 정수 셀 단위.
String? zoneAt(int col, int row, List<SpaceZone> zones) {
  for (final z in zones) {
    if (col >= z.colStart &&
        col < z.colStart + z.colSpan &&
        row >= z.rowStart &&
        row < z.rowStart + z.rowSpan) {
      return z.id;
    }
  }
  return null;
}

/// Zone의 중앙 셀 좌표. 탭→Zone 도착 위치 계산용.
({int col, int row}) zoneCenterCell(SpaceZone z) => (
      col: z.colStart + z.colSpan ~/ 2,
      row: z.rowStart + z.rowSpan ~/ 2,
    );
