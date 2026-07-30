import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:omni_game/services/src/game_engine_service_dart.dart' as dart_impl;

// ── FFI 类型定义 ─────────────────────────────────────────────────────────────

typedef _ShuffleNative = Int32 Function(Int32 boardSize, Pointer<Int32> outPatterns, Int64 seed);
typedef _ShuffleDart = int Function(int boardSize, Pointer<Int32> outPatterns, int seed);

typedef _CheckMatchNative = Int32 Function(Int32 patternA, Int32 patternB);
typedef _CheckMatchDart = int Function(int patternA, int patternB);

typedef _VersionNative = Pointer<Utf8> Function();
typedef _VersionDart = Pointer<Utf8> Function();

// ── 库查找 ────────────────────────────────────────────────────────────────────

DynamicLibrary? _tryOpenLib() {
  try {
    final fromEnv = Platform.environment['OMNIGAME_NATIVE_LIB'];
    if (fromEnv != null && fromEnv.isNotEmpty) {
      return DynamicLibrary.open(fromEnv);
    }

    final libName = Platform.isWindows ? 'omni_game_native.dll' : 'omni_game_native.so';

    // 1. 可执行文件同级目录（flutter build linux 产物）
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final bundled = '$exeDir/$libName';
    if (File(bundled).existsSync()) return DynamicLibrary.open(bundled);

    // 2. 开发环境 native/build/
    final devPath = 'native/build/$libName';
    if (File(devPath).existsSync()) return DynamicLibrary.open(devPath);

    return null; // 找不到 → 回退 Dart stub
  } catch (_) {
    return null;
  }
}

// ── 公开 API（与 Dart stub 同名，支持条件导出）────────────────────────────────

/// 游戏引擎服务（自动选择 C++ FFI 或 Dart fallback）。
class GameEngineService {
  GameEngineService() {
    final lib = _tryOpenLib();
    if (lib != null) {
      _ffi = _FfiBackend(lib);
    } else {
      _dart = dart_impl.GameEngineService();
    }
  }

  _FfiBackend? _ffi;
  dart_impl.GameEngineService? _dart;

  bool get _usingFfi => _ffi != null;

  /// 版本字符串（含后端标识）。
  String get version => _usingFfi ? _ffi!.version : (_dart!.version);

  /// 洗牌。
  List<int> shufflePatterns(int boardSize, {int? seed}) =>
      _usingFfi ? _ffi!.shufflePatterns(boardSize, seed: seed) : _dart!.shufflePatterns(boardSize, seed: seed);

  /// 配对判断。
  bool checkMatch(int patternA, int patternB) =>
      _usingFfi ? _ffi!.checkMatch(patternA, patternB) : _dart!.checkMatch(patternA, patternB);

  void dispose() {
    _dart?.dispose();
  }
}

// ── FFI 内部实现 ─────────────────────────────────────────────────────────────

class _FfiBackend {
  _FfiBackend(DynamicLibrary lib) {
    _shuffle = lib.lookupFunction<_ShuffleNative, _ShuffleDart>('omnigame_shuffle');
    _checkMatch = lib.lookupFunction<_CheckMatchNative, _CheckMatchDart>('omnigame_check_match');
    _versionFn = lib.lookupFunction<_VersionNative, _VersionDart>('omnigame_version');
  }

  late final _ShuffleDart _shuffle;
  late final _CheckMatchDart _checkMatch;
  late final _VersionDart _versionFn;

  String get version => _versionFn().toDartString();

  List<int> shufflePatterns(int boardSize, {int? seed}) {
    assert(boardSize > 0 && boardSize % 2 == 0);
    final ptr = calloc<Int32>(boardSize);
    try {
      final result = _shuffle(boardSize, ptr, seed ?? 0);
      if (result != 0) throw StateError('omnigame_shuffle failed ($result)');
      return List.generate(boardSize, (i) => ptr[i]);
    } finally {
      calloc.free(ptr);
    }
  }

  bool checkMatch(int patternA, int patternB) {
    final r = _checkMatch(patternA, patternB);
    if (r < 0) throw ArgumentError('invalid patterns');
    return r == 1;
  }
}
