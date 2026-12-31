import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';

class MusicLifecycle extends ConsumerStatefulWidget {
  const MusicLifecycle({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<MusicLifecycle> createState() => _MusicLifecycleState();
}

class _MusicLifecycleState extends ConsumerState<MusicLifecycle>
    with WidgetsBindingObserver {
  bool _resumeMusic = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = ref.read(audioServiceProvider);
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _resumeMusic = audio.musicEnabled;
      audio.stopMusic();
    } else if (state == AppLifecycleState.resumed && _resumeMusic) {
      audio.startMusic();
      _resumeMusic = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
