# Workworld — Claude 컨텍스트

## 프로젝트 개요
팀/직장 대상 **가상 오피스 presence 앱**.  
GPS가 아닌, 관리자가 설정한 사무실 맵 위에 귀여운 캐릭터(싸이월드 감성)로 팀원 위치를 실시간 공유.

- 패키지명: `workworld`
- Bundle ID: `com.workworld.app` (Android applicationId, iOS bundle id, Linux APPLICATION_ID 동일)
- Firebase 프로젝트: `workworld-41a33`

## 기술 스택
- **Flutter 3.x** + **Dart 3.x**
- **상태관리**: Riverpod 2.x (riverpod_annotation 코드젠 방식)
- **라우팅**: go_router
- **Backend**: Firebase (Auth, Firestore, Storage, FCM)
- **맵**: InteractiveViewer + CustomPainter (실제 지도 없음, 커스텀 오피스 이미지)

## 아키텍처
Feature-first Clean Architecture Light:
```
features/<feature>/
  data/        — Firebase 호출, Repository 구현체
  domain/      — Entity, Repository 인터페이스
  presentation/ — Page, Widget, Notifier(Riverpod)
```
- **단방향**: UI → Notifier → Repository → Firebase
- **에러**: `fpdart`의 `Either<Failure, T>` 패턴
- **Provider**: `ProviderScope` 최상단 단일 배치

## 핵심 규칙

### 코드 스타일
- 모든 import는 package import 사용 (`always_use_package_imports`)
- `.g.dart` 파일은 커밋하지 않음 (빌드 산출물)
- `print()` 금지 → `debugPrint()` 또는 로거 사용

### Riverpod 패턴
- Notifier는 반드시 `@riverpod` 어노테이션 + codegen 방식
- `ref.watch`는 build() 안에서만, `ref.read`는 이벤트 핸들러에서
- Provider 이름: `<feature>NotifierProvider`, `<feature>RepositoryProvider`

### Firestore 위치 업데이트
- 위치는 `{x: double, y: double}` — 맵 크기 대비 **비율(0.0~1.0)** 로 저장
- 드래그 중 write는 **300ms debounce** 적용 필수
- 전체 문서 `set()` 금지 → 위치 필드만 `update()` 사용

### 맵/캐릭터 렌더링
- 오피스 맵: 어드민이 업로드한 이미지를 `InteractiveViewer`로 감싸기
- 캐릭터 위치: `Positioned` 위젯, `left: mapWidth * x`, `top: mapHeight * y`
- 오프라인 팀원: `Opacity(opacity: 0.4)`

### 네이밍
- Page 클래스: `<Feature>Page`
- Notifier 클래스: `<Feature>Notifier`
- Repository 인터페이스: `<Feature>Repository`
- Entity: `<Feature>Entity`

## Firebase 컬렉션 구조
```
users/{uid}                     — 사용자 프로필 + 캐릭터 설정
spaces/{spaceId}                — 스페이스(사무실) 정보 + 맵 이미지 URL
spaces/{spaceId}/members/{uid}  — 해당 스페이스 내 위치 + 상태 (실시간)
```

## 설정 필요 사항 (수동)
Firebase 연동을 위해 다음 단계가 필요합니다:
1. [Firebase Console](https://console.firebase.google.com)에서 프로젝트 생성
2. `flutterfire configure` 실행 → `lib/firebase_options.dart` 자동 생성
3. Firestore, Auth(Google + Email), Storage, FCM 활성화
4. Android: `google-services.json` → `android/app/`
5. iOS: `GoogleService-Info.plist` → `ios/Runner/`

## 로컬 실행
```bash
# 의존성 설치
flutter pub get

# 코드 생성 (Riverpod codegen)
dart run build_runner build --delete-conflicting-outputs

# 실행
flutter run
```
