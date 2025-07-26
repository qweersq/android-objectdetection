import 'package:audioplayers/audioplayers.dart';

class AlarmHandler {
  static final AudioPlayer _player = AudioPlayer();

  Future<void> startAlarm() async {
    await _player.setReleaseMode(ReleaseMode.loop); // agar bunyi terus
    await _player.play(AssetSource('alarm.mp3')); // file dari assets
  }

  Future<void> stopAlarm() async {
    print('🔕 Mematikan alarm...');
    await _player.stop();
  }
}

// Global instance
final alarmHandler = AlarmHandler();
