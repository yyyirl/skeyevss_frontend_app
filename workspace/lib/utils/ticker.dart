import 'dart:async';

class Ticker {
  Timer? _timer;
  int _intervalSeconds = 10;
  bool _isRunning = false;

  final void Function() onTick;

  Ticker({required this.onTick});

  void start({int? intervalSeconds}) {
    if (_isRunning) return;

    if (intervalSeconds != null) {
      _intervalSeconds = intervalSeconds;
    }

    _timer = Timer.periodic(
      Duration(seconds: _intervalSeconds),
      (timer) {
        onTick();
      },
    );

    _isRunning = true;
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }

  // 重启定时器
  void restart({int? intervalSeconds}) {
    stop();
    start(intervalSeconds: intervalSeconds);
  }

  // 修改间隔时间
  void setInterval(int seconds) {
    if (seconds <= 0) {
      throw ArgumentError('间隔时间必须大于0');
    }

    final wasRunning = _isRunning;
    if (wasRunning) stop();

    _intervalSeconds = seconds;

    if (wasRunning) {
      start();
    }
  }

  bool get isRunning => _isRunning;

  // 获取间隔时间
  int get interval => _intervalSeconds;

  // 销毁
  void dispose() {
    stop();
  }
}
