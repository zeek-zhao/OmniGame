import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('SaveService', () {
    late SaveService service;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      service = SaveService(preferences: SharedPreferencesAsync());
    });

    test('should_return_null_when_no_save_exists', () async {
      expect(await service.load('memory'), isNull);
    });

    test('should_save_and_load_game_record', () async {
      await service.saveBest(const GameSave(mode: 'memory', score: 80, elapsedSeconds: 42));
      final save = await service.load('memory');
      expect(save?.mode, 'memory');
      expect(save?.score, 80);
      expect(save?.elapsedSeconds, 42);
    });

    test('should_keep_existing_record_when_new_score_is_lower', () async {
      await service.saveBest(const GameSave(mode: 'memory', score: 100, elapsedSeconds: 30));
      await service.saveBest(const GameSave(mode: 'memory', score: 40, elapsedSeconds: 10));
      expect((await service.load('memory'))?.score, 100);
    });

    test('should_allow_a_higher_score_to_replace_existing_record', () async {
      await service.saveBest(const GameSave(mode: 'memory', score: 40, elapsedSeconds: 30));
      await service.saveBest(const GameSave(mode: 'memory', score: 100, elapsedSeconds: 20));
      expect((await service.load('memory'))?.score, 100);
      expect((await service.load('memory'))?.elapsedSeconds, 20);
    });

    test('should_keep_saves_separate_by_mode', () async {
      await service.saveBest(const GameSave(mode: 'memory', score: 50, elapsedSeconds: 20));
      await service.saveBest(const GameSave(mode: 'snake', score: 70, elapsedSeconds: 10));
      expect((await service.load('memory'))?.score, 50);
      expect((await service.load('snake'))?.score, 70);
    });

    test('should_clear_a_mode_save', () async {
      await service.saveBest(const GameSave(mode: 'snake', score: 70, elapsedSeconds: 10));
      await service.clear('snake');
      expect(await service.load('snake'), isNull);
    });
  });
}
