import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';

class SpatialAudio {
  static Future<void> enable() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      ));
    } catch (e) { /* session optional */ }
  }
}

class CrossfadePlayer {
  final AudioPlayer player1 = AudioPlayer();
  final AudioPlayer player2 = AudioPlayer();
  AudioPlayer active = AudioPlayer();
  int crossfadeMs = 3000;

  Future<void> playWithCrossfade(String url1, String url2) async {
    await player1.setUrl(url1);
    await player2.setUrl(url2);
    player1.play();
    player1.positionStream.listen((pos) async {
      final dur = player1.duration ?? Duration.zero;
      if (pos > dur - Duration(milliseconds: crossfadeMs)) {
        if (player2.playing == false) {
          player2.play();
          player2.setVolume(0);
          for (var i = 0; i <= 10; i++) {
            await Future.delayed(Duration(milliseconds: crossfadeMs ~/ 10));
            player1.setVolume(1 - (i / 10));
            player2.setVolume(i / 10);
          }
          player1.pause();
        }
      }
    });
  }
}

class Normalizer {
  double targetVolume = 0.8;
  Future<void> normalize(AudioPlayer player) async {
    player.setVolume(targetVolume);
  }
}