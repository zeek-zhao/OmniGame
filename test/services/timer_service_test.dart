import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/services/timer_service.dart';

void main() {
  group('TimerService', () {
    late TimerService timer;

    setUp(() => timer = TimerService());
    tearDown(() => timer.dispose());

    test('should_start_with_elapsed_zero', () {
      expect(timer.elapsed, 0);
      expect(timer.isRunning, isFalse);
    });

    test('should_increment_elapsed_on_tick', () {
      fakeAsync((async) {
        timer.start();
        async.elapse(const Duration(seconds: 3));
        expect(timer.elapsed, 3);
      });
    });

    test('should_emit_ticks_via_stream', () {
      fakeAsync((async) {
        final ticks = <int>[];
        final sub = timer.ticks.listen(ticks.add);
        timer.start();
        async.elapse(const Duration(seconds: 3));
        sub.cancel();
        expect(ticks, [1, 2, 3]);
      });
    });

    test('should_not_start_twice', () {
      fakeAsync((async) {
        timer.start();
        timer.start(); // 重复调用应被忽略
        async.elapse(const Duration(seconds: 2));
        expect(timer.elapsed, 2);
      });
    });

    test('should_stop_and_preserve_elapsed', () {
      fakeAsync((async) {
        timer.start();
        async.elapse(const Duration(seconds: 5));
        timer.stop();
        async.elapse(const Duration(seconds: 5)); // 停止后不再增加
        expect(timer.elapsed, 5);
        expect(timer.isRunning, isFalse);
      });
    });

    test('should_reset_elapsed_to_zero', () {
      fakeAsync((async) {
        timer.start();
        async.elapse(const Duration(seconds: 4));
        timer.reset();
        expect(timer.elapsed, 0);
        expect(timer.isRunning, isFalse);
      });
    });

    test('should_resume_after_stop_and_start', () {
      fakeAsync((async) {
        timer.start();
        async.elapse(const Duration(seconds: 3));
        timer.stop();
        timer.start();
        async.elapse(const Duration(seconds: 2));
        expect(timer.elapsed, 5);
      });
    });
  });
}
