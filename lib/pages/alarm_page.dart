import 'package:flutter/material.dart';

import '../services/alarm_audio_handler.dart';

class AlarmPage extends StatefulWidget {
  const AlarmPage({super.key});

  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  // final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    // 🔁 Animasi berkedip merah-putih
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.red.shade800,
      end: Colors.white,
    ).animate(_controller);

    // _playAlarmSound();
  }

  // Future<void> _playAlarmSound() async {
  //   await _audioPlayer.setReleaseMode(ReleaseMode.loop);
  //   await _audioPlayer.play(AssetSource('alarm.mp3')); // from res/raw
  // }

  // Future<void> _stopAlarmSound() async {
  //   await _audioPlayer.stop();
  // }

  // @override
  // void dispose() {
  //   _controller.dispose();
  //   _audioPlayer.dispose(); // 🚫 stop and clean up audio
  //   super.dispose();
  // }

  void _handleAlarmAcknowledged() async {
    // await _stopAlarmSound(); // 🔕 stop alarm
    await alarmHandler.stopAlarm();
    Navigator.of(context).pop(); // ⬅️ Kembali ke halaman sebelumnya
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            color: _colorAnimation.value,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 100,
                    color: Colors.black,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'ALARM TERDETEKSI!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _handleAlarmAcknowledged,
                    icon: const Icon(Icons.check),
                    label: const Text('Matikan Alarm'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
