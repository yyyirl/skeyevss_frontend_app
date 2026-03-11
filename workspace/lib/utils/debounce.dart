import 'dart:async';

class Debounce {
  static final Debounce _instance = Debounce._internal();

  factory Debounce() {
    return _instance;
  }

  Debounce._internal();

  static Debounce get instance => _instance;

  final Map<String, Timer> _timers = {};

  void call(Function fn, {int ms = 500, String? key}) {
    final String uniqueKey = key ?? fn.hashCode.toString();
    _timers[uniqueKey]?.cancel();
    _timers[uniqueKey] = Timer(Duration(milliseconds: ms), () {
      fn();
    });
  }

  void cancel(String key) {
    _timers[key]?.cancel();
    _timers.remove(key);
  }

  void clear() {
    _timers.forEach((key, timer) {
      timer.cancel();
    });
    _timers.clear();
  }
}
