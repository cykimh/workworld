import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/auth/presentation/auth_notifier.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';
import 'package:workworld/shared/widgets/workworld_text_field.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _nameCtrl = TextEditingController();
  final _jobTitleCtrl = TextEditingController();
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _jobTitleCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이름을 입력해주세요.')),
      );
      return;
    }
    setState(() => _isSaving = true);
    final ok = await ref.read(authNotifierProvider.notifier).updateProfile(
          displayName: name,
          jobTitle: _jobTitleCtrl.text.trim().isEmpty
              ? null
              : _jobTitleCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? '저장됐어요' : '저장 실패')),
    );
  }

  Future<void> _signOut() async {
    await ref.read(authNotifierProvider.notifier).signOut();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('내 프로필')),
      body: userAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(child: Text('오류: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('사용자 정보가 없습니다.'));
          }
          if (!_initialized) {
            _nameCtrl.text = user.displayName;
            _jobTitleCtrl.text = user.jobTitle ?? '';
            _initialized = true;
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  user.email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                WorkworldTextField(
                  label: AppStrings.displayName,
                  controller: _nameCtrl,
                ),
                const SizedBox(height: 16),
                WorkworldTextField(
                  label: '직급 (예: 사원, 대리, 팀장)',
                  controller: _jobTitleCtrl,
                ),
                const SizedBox(height: 24),
                WorkworldButton(
                  label: AppStrings.save,
                  isLoading: _isSaving,
                  onPressed: _save,
                  width: double.infinity,
                ),
                const SizedBox(height: 12),
                WorkworldButton(
                  label: '캐릭터 다시 꾸미기',
                  variant: WorkworldButtonVariant.outlined,
                  onPressed: () => context.push('/character/select'),
                  width: double.infinity,
                ),
                const Spacer(),
                WorkworldButton(
                  label: '로그아웃',
                  variant: WorkworldButtonVariant.ghost,
                  onPressed: _signOut,
                  width: double.infinity,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
