import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/auth/presentation/auth_notifier.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';
import 'package:workworld/shared/widgets/workworld_text_field.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen(authNotifierProvider, (_, next) {
      next.whenOrNull(
        data: (user) {
          if (user != null) context.go('/character/select');
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.register),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              WorkworldTextField(
                label: AppStrings.displayName,
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              WorkworldTextField(
                label: AppStrings.email,
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              WorkworldTextField(
                label: AppStrings.password,
                controller: _passwordCtrl,
                obscureText: true,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 24),
              WorkworldButton(
                label: AppStrings.register,
                isLoading: authState.isLoading,
                onPressed: () => ref
                    .read(authNotifierProvider.notifier)
                    .registerWithEmail(
                      email: _emailCtrl.text.trim(),
                      password: _passwordCtrl.text,
                      displayName: _nameCtrl.text.trim(),
                    ),
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
