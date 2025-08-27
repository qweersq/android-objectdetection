import 'package:audioplayers/audioplayers.dart';

class AlarmHandler {
  static final AudioPlayer _player = AudioPlayer();

  Future<void> startAlarm() async {
    try {
      print('🔊 Memulai alarm...');
      print('📁 Mencoba memuat file: alarm.mp3');

      // Set volume ke maksimum
      await _player.setVolume(1.0);
      print('🔊 Volume diset ke maksimum');

      // Set release mode ke loop
      await _player.setReleaseMode(ReleaseMode.loop);
      print('🔄 Release mode diset ke loop');

      // Coba play audio dari assets
      try {
        await _player.play(AssetSource('alarm.mp3'));
        print('▶️ Audio mulai diputar dari AssetSource');
      } catch (assetError) {
        print('❌ Error dengan AssetSource: $assetError');
        // Coba dengan path alternatif
        try {
          await _player.play(AssetSource('assets/alarm.mp3'));
          print('▶️ Audio mulai diputar dari path alternatif');
        } catch (pathError) {
          print('❌ Error dengan path alternatif: $pathError');
          throw Exception('Tidak dapat memuat file audio: $pathError');
        }
      }

      // Cek status setelah beberapa detik
      await Future.delayed(const Duration(milliseconds: 1000));
      final state = _player.state;
      print('📊 Status Audio Player: $state');

      if (state == PlayerState.playing) {
        print('✅ Audio berhasil dimulai dan sedang bermain');
      } else {
        print('⚠️ Audio tidak sedang bermain, status: $state');
        // Coba restart audio
        print('🔄 Mencoba restart audio...');
        await _player.stop();
        await Future.delayed(const Duration(milliseconds: 500));
        await _player.play(AssetSource('alarm.mp3'));
        print('🔄 Audio direstart');
      }
    } catch (e) {
      print('❌ Error saat memulai alarm: $e');
      print('🔍 Detail error: ${e.toString()}');
    }
  }

  Future<void> stopAlarm() async {
    try {
      print('🔕 Mematikan alarm...');
      await _player.stop();
      print('✅ Alarm berhasil dimatikan');
    } catch (e) {
      print('❌ Error saat mematikan alarm: $e');
    }
  }

  // Fungsi untuk mengecek status audio
  Future<void> checkAudioStatus() async {
    try {
      final state = _player.state;
      print('📊 Status Audio Player: $state');

      if (state == PlayerState.playing) {
        print('🎵 Audio sedang bermain');
      } else if (state == PlayerState.stopped) {
        print('⏹️ Audio berhenti');
      } else if (state == PlayerState.completed) {
        print('✅ Audio selesai');
      } else {
        print('❓ Status audio tidak diketahui: $state');
      }
    } catch (e) {
      print('❌ Error saat cek status audio: $e');
    }
  }
}

// Global instance
final alarmHandler = AlarmHandler();
