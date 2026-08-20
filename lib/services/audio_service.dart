import 'dart:async';

import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:web_socket_channel/io.dart';

import '../core/network/robot_config.dart';

abstract class AudioService {
  Future<bool> requestMicrophonePermission();
  Future<void> startTalk();
  Future<void> stopTalk();
  Future<void> playLullaby();
  Future<void> stopLullaby();
  void dispose();
}

class MockAudioService implements AudioService {
  @override
  Future<bool> requestMicrophonePermission() async => true;

  @override
  Future<void> startTalk() async {}

  @override
  Future<void> stopTalk() async {}

  @override
  Future<void> playLullaby() async {}

  @override
  Future<void> stopLullaby() async {}

  @override
  void dispose() {}
}

class RobotAudioService implements AudioService {
  RobotAudioService({
    required this.config,
  });

  final RobotConfig config;

  final AudioRecorder _recorder = AudioRecorder();

  IOWebSocketChannel? _talkChannel;
  StreamSubscription<List<int>>? _audioSubscription;

  bool _talking = false;

  @override
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  @override
  Future<void> startTalk() async {
    if (_talking) return;

    final allowed = await requestMicrophonePermission();

    if (!allowed) {
      throw Exception('Microphone permission denied.');
    }

    IOWebSocketChannel? channel;

    try {
      final uri = Uri.parse(
        'ws://${config.ip}:${config.port}/audio/talk',
      );

      print('Connecting to audio WebSocket: $uri');

      channel = IOWebSocketChannel.connect(
        uri,
        connectTimeout: const Duration(seconds: 5),
      );

      // Wait until Raspberry Pi actually accepts the connection
      await channel.ready;

      print('Audio WebSocket connected');

      _talkChannel = channel;

      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      var totalBytes = 0;

      _audioSubscription = stream.listen(
            (audioData) {
          final activeChannel = _talkChannel;

          if (activeChannel == null) return;

          activeChannel.sink.add(audioData);

          totalBytes += audioData.length;

          if (totalBytes % 32000 < audioData.length) {
            print('Audio sent: $totalBytes bytes');
          }
        },
        onError: (error) {
          print('Microphone error: $error');
        },
      );

      _talking = true;

      print('Microphone streaming started');
    } catch (e) {
      print('START TALK ERROR: $e');

      _talking = false;

      await _audioSubscription?.cancel();
      _audioSubscription = null;

      try {
        await _recorder.stop();
      } catch (_) {}

      try {
        await channel?.sink.close();
      } catch (_) {}

      _talkChannel = null;

      rethrow;
    }
  }

  @override
  Future<void> stopTalk() async {
    if (!_talking) return;

    _talking = false;

    await _audioSubscription?.cancel();
    _audioSubscription = null;

    await _recorder.stop();

    await _talkChannel?.sink.close();
    _talkChannel = null;
  }

  @override
  Future<void> playLullaby() async {}

  @override
  Future<void> stopLullaby() async {}

  @override
  void dispose() {
    _audioSubscription?.cancel();
    _talkChannel?.sink.close();
    _recorder.dispose();
  }
}

AudioService buildAudioService({
  required RobotConfig config,
  required bool mockMode,
}) {
  return mockMode
      ? MockAudioService()
      : RobotAudioService(config: config);
}