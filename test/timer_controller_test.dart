import 'package:dumb_charades/services/timer_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts down to zero and completes', () async {
    var ticks = <int>[];
    var completed = false;

    final controller = TimerController(
      totalSeconds: 2,
      onTick: ticks.add,
      onComplete: () => completed = true,
    );

    controller.start();
    await Future<void>.delayed(const Duration(seconds: 3));
    controller.dispose();

    expect(completed, isTrue);
    expect(ticks.any((t) => t == 0), isTrue);
  });

  test('stop clears running state', () {
    var completed = false;
    final controller = TimerController(
      totalSeconds: 60,
      onTick: (_) {},
      onComplete: () => completed = true,
    );
    controller.start();
    controller.stop();
    expect(controller.isRunning, isFalse);
    expect(completed, isFalse);
  });
}
