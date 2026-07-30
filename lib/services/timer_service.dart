import 'dart:async';

/// 游戏计时器，基于 Stream 推送已经过的秒数。
class TimerService {
  TimerService({Duration tick = const Duration(seconds: 1)}) : _tick = tick;

  final Duration _tick;
  Timer? _timer;
  final _controller = StreamController<int>.broadcast();
  int _elapsed = 0;
  bool _running = false;

  /// 已经过的秒数。
  int get elapsed => _elapsed;

  bool get isRunning => _running;

  /// 计时事件流（每秒触发一次）。
  Stream<int> get ticks => _controller.stream;

  /// 开始计时（若已运行则忽略）。
  void start() {
    if (_running) return;
    _running = true;
    _timer = Timer.periodic(_tick, (_) {
      _elapsed++;
      _controller.add(_elapsed);
    });
  }

  /// 停止计时（保留当前时间）。
  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  /// 重置并停止。
  void reset() {
    stop();
    _elapsed = 0;
  }

  void dispose() {
    reset();
    _controller.close();
  }
}
