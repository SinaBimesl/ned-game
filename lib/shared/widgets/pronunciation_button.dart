import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../data/models/vocabulary_word.dart';

class PronunciationButton extends ConsumerWidget {
  const PronunciationButton({super.key, required this.word});
  final VocabularyWord word;
  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    icon: const Icon(Icons.volume_up_rounded),
    label: const Text('Listen'),
    onPressed: () async {
      final audio = ref.read(audioServiceProvider);
      if (!audio.soundEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enable sound in Settings to hear the word.'),
          ),
        );
        return;
      }
      await audio.playWord(word);
      if (context.mounted && !audio.lastSpeechWorked) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Install an English voice in your device’s Text-to-speech settings.',
            ),
          ),
        );
      }
    },
  );
}
