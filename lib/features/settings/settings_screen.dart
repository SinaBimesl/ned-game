import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/category_style.dart';
import '../../data/models/vocabulary_word.dart';
import '../home/progress_controller.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Map<String, String> _languages = <String, String>{
    'en': 'English',
    'fa': 'فارسی',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        children: [
          SwitchListTile(
            title: const Text(AppStrings.music),
            secondary: const Icon(Icons.music_note_rounded),
            value: settings.musicEnabled,
            onChanged: controller.setMusicEnabled,
          ),
          SwitchListTile(
            title: const Text(AppStrings.sound),
            secondary: const Icon(Icons.volume_up_rounded),
            value: settings.soundEnabled,
            onChanged: controller.setSoundEnabled,
          ),
          const Divider(height: 32),
          _SectionLabel(AppStrings.ageGroup),
          RadioGroup<DifficultyLevel>(
            groupValue: settings.ageLevel,
            onChanged: (value) {
              if (value != null) controller.setAgeLevel(value);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final level in DifficultyLevel.values)
                  RadioListTile<DifficultyLevel>(
                    title: Text(LevelStyle.label(level)),
                    subtitle: Text(LevelStyle.blurb(level)),
                    secondary: Icon(
                      LevelStyle.icon(level),
                      color: LevelStyle.color(level),
                    ),
                    value: level,
                  ),
              ],
            ),
          ),
          const Divider(height: 32),
          _SectionLabel(AppStrings.language),
          RadioGroup<String>(
            groupValue: settings.languageCode,
            onChanged: (value) {
              if (value != null) controller.setLanguage(value);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final entry in _languages.entries)
                  RadioListTile<String>(
                    title: Text(entry.value),
                    value: entry.key,
                  ),
              ],
            ),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.restart_alt_rounded),
            title: const Text(AppStrings.resetProgress),
            subtitle: const Text(AppStrings.resetBlurb),
            onTap: () => _confirmReset(context, ref),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '${AppConstants.appName} - ${AppConstants.tagline}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'Your level and best score will be set back to the start.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(progressControllerProvider.notifier).reset();
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
