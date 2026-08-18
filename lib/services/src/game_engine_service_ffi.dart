import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// ── FFI 类型定义 ──────────────────────────────────────────────────────────────

typedef _ShuffleNative = Int32 Function(Int32 boardSize, Pointer<Int32> outPatterns, Int64 seed);
typedef _ShuffleDart = int Function(int boardSize, Pointer<Int32> outPatterns, int seed);

typedef _CheckMatchNative = Int32 Function(Int32 patternA, Int32 patternB);
typedef _CheckMatchDart = int Function(int patternA, int patternB);

typedef _VersionNative = Pointer<Utf8> Function();
typedef _VersionDart = Pointer<Utf8> Function();

// ── 库加载 ────────────────────────────────────────────────────────────────────

/// 查找 omni_game_native 共享库。
///
/// 查找顺序：
/// 1. 环境变量 OMNIGAME_NATIVE_LIB（测试环境覆盖）
/// 2. 可执行文件同级目录
/// 3. 项目 native/build/（开发环境）
DynamicLibrary _openLib() {
  final fromEnv = Platform.environment['OMNIGAME_NATIVE_LIB'];
  if (fromEnv != null && fromEnv.isNotEmpty) {
    return DynamicLibrary.open(fromEnv);
  }

  final libName = Platform.isWindows ? 'omni_game_native.dll' : 'omni_game_native.so';

  // 可执行文件同级（flutter build linux 产物目录）
  final exeDir = File(Platform.resolvedExecutable).parent.path;
  final bundled = '$exeDir/$libName';
  if (File(bundled).existsSync()) {
    return DynamicLibrary.open(bundled);
  }

  // 开发环境 fallback（native/build/）
  final devPath = 'native/build/$libName';
  return DynamicLibrary.open(devPath);
}

// ── 服务实现 ──────────────────────────────────────────────────────────────────

/// C++ FFI 实现（Linux / Android / iOS / Desktop 原生平台）。
class GameEngineService {
  GameEngineService() : _lib = _openLib() {
    _shuffle = _lib.lookupFunction<_ShuffleNative, _ShuffleDart>('omnigame_shuffle');
    _checkMatch = _lib.lookupFunction<_CheckMatchNative, _CheckMatchDart>('omnigame_check_match');
    _versionFn = _lib.lookupFunction<_VersionNative, _VersionDart>('omnigame_version');
  }

  final DynamicLibrary _lib;
  late final _ShuffleDart _shuffle;
  late final _CheckMatchDart _checkMatch;
  late final _VersionDart _versionFn;

  /// 洗牌，返回 [boardSize] 个 pattern 索引。
  List<int> shufflePatterns(int boardSize, {int? seed}) {
    assert(boardSize > 0 && boardSize % 2 == 0, 'boardSize 必须为正偶数');
    final ptr = calloc<Int32>(boardSize);
    try {
      final result = _shuffle(boardSize, ptr, seed ?? 0);
      if (result != 0) throw StateError('omnigame_shuffle failed (code $result)');
      return List.generate(boardSize, (i) => ptr[i]);
    } finally {
      calloc.free(ptr);
    }
  }

  /// 判断两个 pattern 是否相同。
  bool checkMatch(int patternA, int patternB) {
    final result = _checkMatch(patternA, patternB);
    if (result < 0) throw ArgumentError('omnigame_check_match: invalid patterns');
    return result == 1;
  }

  /// 版本字符串。
  String get version => _versionFn().toDartString();

  void dispose() {}
}
