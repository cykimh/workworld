import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workworld/core/constants/app_colors.dart';
import 'package:workworld/core/constants/app_strings.dart';
import 'package:workworld/features/auth/presentation/auth_notifier.dart';
import 'package:workworld/features/character/domain/character_config.dart';
import 'package:workworld/features/character/presentation/character_widget.dart';
import 'package:workworld/shared/widgets/workworld_button.dart';

class CharacterSelectPage extends ConsumerStatefulWidget {
  const CharacterSelectPage({super.key});

  @override
  ConsumerState<CharacterSelectPage> createState() =>
      _CharacterSelectPageState();
}

class _CharacterSelectPageState
    extends ConsumerState<CharacterSelectPage> {
  CharacterConfig _config = CharacterConfig.defaults;
  bool _isSaving = false;

  Future<void> _onConfirm() async {
    setState(() => _isSaving = true);
    final success = await ref
        .read(authNotifierProvider.notifier)
        .saveCharacterConfig(_config);
    if (!context.mounted) return;
    if (success) {
      context.go('/space');
    } else {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('캐릭터 저장에 실패했습니다.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.selectCharacter)),
      body: Column(
        children: [
          // 미리보기
          Container(
            height: 180,
            alignment: Alignment.center,
            child: CharacterWidget(
              config: _config,
              size: 100,
              label: '나',
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionTitle(title: '피부 톤'),
                const SizedBox(height: 8),
                _ColorPicker(
                  colors: CharacterConfig.availableSkinTones,
                  selectedColor: _config.skinColor,
                  onSelect: (color) => setState(
                    () => _config = _config.copyWith(
                      skinColorHex: color.toARGB32(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: '머리색'),
                const SizedBox(height: 8),
                _ColorPicker(
                  colors: CharacterConfig.availableHairColors,
                  selectedColor: _config.hairColor,
                  onSelect: (color) => setState(
                    () => _config = _config.copyWith(
                      hairColorHex: color.toARGB32(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: '복장 색'),
                const SizedBox(height: 8),
                _ColorPicker(
                  colors: const [
                    AppColors.primary,
                    AppColors.secondary,
                    AppColors.accent,
                    Color(0xFF5BC97C),
                    Color(0xFFFF6B6B),
                    Color(0xFF6B6B80),
                  ],
                  selectedColor: _config.outfitColor,
                  onSelect: (color) => setState(
                    () => _config = _config.copyWith(
                      outfitColorHex: color.toARGB32(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: WorkworldButton(
              label: _isSaving ? '저장 중...' : AppStrings.confirm,
              onPressed: _isSaving ? null : _onConfirm,
              width: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.labelLarge,
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.colors,
    required this.selectedColor,
    required this.onSelect,
  });

  final List<Color> colors;
  final Color selectedColor;
  final ValueChanged<Color> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: colors.map((color) {
        final isSelected = color.toARGB32() == selectedColor.toARGB32();
        return GestureDetector(
          onTap: () => onSelect(color),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withAlpha(102),
                        blurRadius: 6,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}
