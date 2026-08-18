import 'package:shared_preferences/shared_preferences.dart';

/// 本地游戏存档。
class GameSave {
  const GameSave({required this.mode, required this.score, required this.elapsedSeconds});

  final String mode;
  final int score;
  final int elapsedSeconds;
}

/// 本地存档服务。
///
/// 每个游戏模式保存一条最佳记录。Web 端由 shared_preferences 使用浏览器
/// localStorage，原生平台使用系统本地偏好存储，不依赖网络或远程服务。
class SaveService {
  SaveService({SharedPreferencesAsync? preferences}) : _preferences = preferences;

  static const _prefix = 'omnigame.save.';
  final SharedPreferencesAsync? _preferences;
  SharedPreferencesAsync get _store => _preferences ?? SharedPreferencesAsync();

  Future<void> saveBest(GameSave save) async {
    final current = await load(save.mode);
    if (current != null && current.score > save.score) return;
    await _store.setString('$_prefix${save.mode}.mode', save.mode);
    await _store.setInt('$_prefix${save.mode}.score', save.score);
    await _store.setInt('$_prefix${save.mode}.elapsed', save.elapsedSeconds);
  }

  Future<GameSave?> load(String mode) async {
    final score = await _store.getInt('$_prefix$mode.score');
    final elapsed = await _store.getInt('$_prefix$mode.elapsed');
    if (score == null || elapsed == null) return null;
    return GameSave(mode: mode, score: score, elapsedSeconds: elapsed);
  }

  Future<void> clear(String mode) async {
    await _store.remove('$_prefix$mode.mode');
    await _store.remove('$_prefix$mode.score');
    await _store.remove('$_prefix$mode.elapsed');
  }
}
