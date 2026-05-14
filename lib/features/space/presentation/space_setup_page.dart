import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/space/presentation/space_notifier.dart';
import 'package:workworld/shared/providers/firebase_providers.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';
import 'package:workworld/shared/widgets/workworld_text_field.dart';

class SpaceSetupPage extends ConsumerStatefulWidget {
  const SpaceSetupPage({super.key});

  @override
  ConsumerState<SpaceSetupPage> createState() => _SpaceSetupPageState();
}

class _SpaceSetupPageState extends ConsumerState<SpaceSetupPage> {
  final _nameCtrl = TextEditingController();
  File? _mapImageFile;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
    );
    if (picked != null) {
      setState(() => _mapImageFile = File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final spaceState = ref.watch(spaceNotifierProvider);

    ref.listen(spaceNotifierProvider, (_, next) {
      next.whenOrNull(
        data: (space) {
          if (space != null) context.go('/office/${space.id}');
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.createSpace)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkworldTextField(
              label: AppStrings.spaceName,
              controller: _nameCtrl,
              autofocus: true,
            ),
            const SizedBox(height: 20),
            const Text('사무실 맵 이미지'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withAlpha(77),
                    style: BorderStyle.solid,
                  ),
                ),
                child: _mapImageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          _mapImageFile!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 40, color: AppColors.primary),
                          SizedBox(height: 8),
                          Text(
                            AppStrings.uploadMapImage,
                            style: TextStyle(color: AppColors.primary),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '(나중에 추가해도 됩니다)',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const Spacer(),
            WorkworldButton(
              label: AppStrings.createSpace,
              isLoading: spaceState.isLoading,
              onPressed: () {
                final uid = ref.read(currentUidProvider);
                if (uid == null) return;
                ref.read(spaceNotifierProvider.notifier).createSpace(
                      name: _nameCtrl.text.trim(),
                      adminUid: uid,
                      mapImageFile: _mapImageFile,
                    );
              },
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
