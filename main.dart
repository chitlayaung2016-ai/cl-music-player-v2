import 'package:audio_service/audio_service.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioHandler = await AudioService.init(
    builder: () => MusicHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.clmusic.player.channel.audio',
      androidNotificationChannelName: 'CL MUSIC Player',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );

  runApp(CLMusicApp(audioHandler: audioHandler));
}

class MusicHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  MusicHandler() {
    _player.onPlayerStateChanged.listen((state) {
      final playing = state == PlayerState.playing;
      playbackState.add(
        playbackState.value.copyWith(
          controls: [
            MediaControl.skipToPrevious,
            playing ? MediaControl.pause : MediaControl.play,
            MediaControl.skipToNext,
            MediaControl.stop,
          ],
          androidCompactActionIndices: const [0, 1, 2],
          processingState: AudioProcessingState.ready,
          playing: playing,
        ),
      );
    });
  }

  @override
  Future<void> play() async {
    await _player.resume();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    playbackState.add(
      playbackState.value.copyWith(
        processingState: AudioProcessingState.idle,
        playing: false,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async {
    final item = MediaItem(
      id: mediaId,
      title: extras?['title'] as String? ?? 'CL MUSIC Track',
      artist: extras?['artist'] as String? ?? 'Offline Audio',
    );
    mediaItem.add(item);

    if (mediaId.startsWith('http://') || mediaId.startsWith('https://')) {
      await _player.play(UrlSource(mediaId));
    } else {
      await _player.play(DeviceFileSource(mediaId));
    }
  }
}

class CLMusicApp extends StatelessWidget {
  final AudioHandler audioHandler;

  const CLMusicApp({super.key, required this.audioHandler});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CL MUSIC Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(title: const Text('CL MUSIC Player')),
        body: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                iconSize: 48,
                icon: const Icon(Icons.play_arrow),
                onPressed: () => audioHandler.play(),
              ),
              const SizedBox(width: 24),
              IconButton(
                iconSize: 48,
                icon: const Icon(Icons.pause),
                onPressed: () => audioHandler.pause(),
              ),
              const SizedBox(width: 24),
              IconButton(
                iconSize: 48,
                icon: const Icon(Icons.stop),
                onPressed: () => audioHandler.stop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
