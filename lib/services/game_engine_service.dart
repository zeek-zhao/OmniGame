/// 游戏引擎服务抽象接口。
///
/// 在原生平台（Linux/Android/iOS/Desktop）使用 C++ FFI 实现，
/// 在 Web 平台使用纯 Dart 实现。
///
/// 通过条件导出，消费方只需 import 本文件。
library;

export 'package:omni_game/services/src/game_engine_service_dart.dart'
    if (dart.library.ffi) 'package:omni_game/services/src/game_engine_service_ffi.dart';
