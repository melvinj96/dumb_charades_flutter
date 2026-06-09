import 'dart:async';

/// Elapsed-time based countdown for background/resume accuracy.
class TimerController {
  TimerController({
    required this.totalSeconds,
    required this.onTick,
    required this.onComplete,
  });

  final int totalSeconds;
  final void Function(int remainingSeconds) onTick;
  final VoidCallback onComplete;

  DateTime? _deadline;
  Timer? _timer;
  bool _completed = false;
  int? _pausedRemaining;

  int get remainingSeconds {
    if (_pausedRemaining != null) return _pausedRemaining!;
    if (_deadline == null) return totalSeconds;
    final left = _deadline!.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  bool get isRunning => _timer != null && !_completed;

  bool get isPaused => _pausedRemaining != null;

  void start() {
    if (totalSeconds <= 0) return;
    stop();
    _completed = false;
    _deadline = DateTime.now().add(Duration(seconds: totalSeconds));
    onTick(remainingSeconds);
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final left = remainingSeconds;
      onTick(left);
      if (left <= 0) {
        stop();
        if (!_completed) {
          _completed = true;
          onComplete();
        }
      }
    });
  }

  void pause() {
    if (_timer == null || _completed) return;
    _pausedRemaining = remainingSeconds;
    _timer?.cancel();
    _timer = null;
    _deadline = null;
  }

  void resume() {
    if (_pausedRemaining == null || _completed) return;
    final left = _pausedRemaining!;
    _pausedRemaining = null;
    if (left <= 0) {
      _completed = true;
      onComplete();
      return;
    }
    _deadline = DateTime.now().add(Duration(seconds: left));
    onTick(left);
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final remaining = remainingSeconds;
      onTick(remaining);
      if (remaining <= 0) {
        stop();
        if (!_completed) {
          _completed = true;
          onComplete();
        }
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _deadline = null;
    _pausedRemaining = null;
  }

  void dispose() {
    stop();
  }
}

typedef VoidCallback = void Function();
