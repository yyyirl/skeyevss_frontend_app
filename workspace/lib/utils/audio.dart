import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:record/record.dart';

import '../repositories/foundations/types/base.dart';

class RealtimeAudioCapture {
  final int sampleRate;
  final int sampleBits;
  final int sendIntervalMs;
  final Function(Uint8List audioData) callback;
  final Function(String message, MessageType type) hint;

  late final AudioRecorder _recorder;
  StreamSubscription<Uint8List>? _subscription;
  bool _isRecording = false;

  // 缓冲区
  final List<int> _buffer = <int>[];

  RealtimeAudioCapture({
    this.sampleRate = 16000,
    this.sampleBits = 16,
    this.sendIntervalMs = 20,
    required this.callback,
    required this.hint,
  }) : _recorder = AudioRecorder();

  Future<void> start() async {
    if (_isRecording) return;

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        hint('麦克风权限被拒绝', MessageType.error);
        return;
      }

      final config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
        bitRate: sampleRate * 16,
      );

      // 启动流式录音
      _isRecording = true;
      _recorder.startStream(config).then((Stream<Uint8List> audioStream) {
        _subscription = audioStream.listen(
          (Uint8List chunk) {
            _buffer.addAll(chunk);

            final targetBytes = (sampleRate * 2 * sendIntervalMs / 1000).ceil();
            while (_buffer.length >= targetBytes && _isRecording) {
              final sendData = Uint8List.fromList(_buffer.sublist(0, targetBytes));
              _buffer.removeRange(0, targetBytes);
              callback(sendData);
            }
          },
          onError: (error) {
            hint('录音流错误: $error', MessageType.error);
            stop();
          },
        );
      }).catchError((err) {
        hint('启动录音流失败: $err', MessageType.error);
        _isRecording = false;
      });
    } catch (e) {
      hint('启动录音失败: $e', MessageType.error);
      _isRecording = false;
    }
  }

  Future<void> stop() async {
    if (!_isRecording) return;
    await _subscription?.cancel();
    await _recorder.stop();
    _subscription = null;
    _buffer.clear();
    _isRecording = false;
  }

  bool get isRecording => _isRecording;

  double getVolumePercent(Uint8List? audioData) {
    if (audioData == null || audioData.isEmpty) return 0.0;

    final length = audioData.length ~/ 2;
    if (length == 0) return 0.0;

    double sumSquares = 0.0;
    for (int i = 0; i < audioData.length - 1; i += 2) {
      final lowByte = audioData[i];
      final highByte = audioData[i + 1];
      int sample = lowByte + (highByte << 8);
      if (sample >= 0x8000) {
        sample -= 0x10000;
      }
      final normalized = sample / 32768.0;
      sumSquares += normalized * normalized;
    }

    final rms = math.sqrt(sumSquares / length);
    final percent = (rms * 100).clamp(0.0, 100.0);
    return percent;
  }
}
