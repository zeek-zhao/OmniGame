@TestOn('linux || windows || mac-os')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/services/src/game_engine_service_ffi.dart';

void main() {
  // 仅在编译产物存在时运行（CI 中先 build_native.sh）
  setUpAll(() {
    final soPath = Platform.environment['OMNIGAME_NATIVE_LIB'] ?? 'native/build/omni_game_native.so';
    if (!File(soPath).existsSync()) {
      // 跳过：告知用户先编译
      markTestSkipped('native lib not found at $soPath — run scripts/build_native.sh first');
    }
  });

  group('GameEngineService (FFI)', () {
    late GameEngineService service;

    setUp(() {
      service = GameEngineService();
    });

    tearDown(() => service.dispose());

    test('should_return_version_string', () {
      expect(service.version, isNotEmpty);
    });

    test('should_shuffle_16_cards_with_correct_pair_counts', () {
      final patterns = service.shufflePatterns(16);
      expect(patterns.length, 16);
      final counts = <int, int>{};
      for (final p in patterns) {
        counts[p] = (counts[p] ?? 0) + 1;
      }
      for (final c in counts.values) {
        expect(c, 2, reason: '每个 pattern 应出现 2 次');
      }
      expect(counts.length, 8);
    });

    test('should_produce_deterministic_result_with_same_seed', () {
      final a = service.shufflePatterns(16, seed: 42);
      final b = service.shufflePatterns(16, seed: 42);
      expect(a, equals(b));
    });

    test('should_produce_different_results_with_different_seeds', () {
      final a = service.shufflePatterns(16, seed: 1);
      final b = service.shufflePatterns(16, seed: 2);
      expect(a, isNot(equals(b)));
    });

    test('should_return_true_when_patterns_match', () {
      expect(service.checkMatch(3, 3), isTrue);
    });

    test('should_return_false_when_patterns_differ', () {
      expect(service.checkMatch(3, 5), isFalse);
    });
  });
}
