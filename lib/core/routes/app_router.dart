import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workworld/features/auth/presentation/login_page.dart';
import 'package:workworld/features/auth/presentation/profile_page.dart';
import 'package:workworld/features/auth/presentation/register_page.dart';
import 'package:workworld/features/character/presentation/character_select_page.dart';
import 'package:workworld/features/presence/presentation/office_map_page.dart';
import 'package:workworld/features/space/presentation/join_space_page.dart';
import 'package:workworld/features/space/presentation/space_admin_page.dart';
import 'package:workworld/features/space/presentation/space_setup_page.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoading = authState.isLoading || currentUser.isLoading;
      if (isLoading) return null;

      final isLoggedIn = authState.valueOrNull != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/register';
      final isCharacterRoute = loc == '/character/select';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) {
        // 캐릭터 미설정 시 캐릭터 선택 페이지로
        final user = currentUser.valueOrNull;
        if (user != null && user.characterConfig == null) {
          return '/character/select';
        }
        return '/space';
      }
      // 로그인 상태에서 캐릭터 미설정이면 캐릭터 선택 강제
      if (isLoggedIn && !isCharacterRoute && !isAuthRoute) {
        final user = currentUser.valueOrNull;
        if (user != null && user.characterConfig == null) {
          return '/character/select';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: '/space',
        builder: (_, __) => const JoinSpacePage(),
      ),
      GoRoute(
        path: '/space/create',
        builder: (_, __) => const SpaceSetupPage(),
      ),
      GoRoute(
        path: '/character/select',
        builder: (_, __) => const CharacterSelectPage(),
      ),
      GoRoute(
        path: '/office/:spaceId',
        builder: (_, state) => OfficeMapPage(
          spaceId: state.pathParameters['spaceId']!,
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, __) => const ProfilePage(),
      ),
      GoRoute(
        path: '/space/:spaceId/admin',
        builder: (_, state) => SpaceAdminPage(
          spaceId: state.pathParameters['spaceId']!,
        ),
      ),
    ],
  );
});
