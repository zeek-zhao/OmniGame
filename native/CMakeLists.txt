cmake_minimum_required(VERSION 3.14)
project(omni_game_native VERSION 0.3.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 所有符号默认隐藏，只导出明确标记的
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN ON)

# 共享库（.so / .dll / .dylib）
add_library(omni_game_native SHARED
    src/game_engine.cpp
)

target_include_directories(omni_game_native
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# 严格编译警告
if(MSVC)
    target_compile_options(omni_game_native PRIVATE /W4 /WX)
else()
    target_compile_options(omni_game_native PRIVATE
        -Wall -Wextra -Wpedantic -Werror
        -fvisibility=default   # extern "C" 函数使用默认可见性
    )
endif()

# 去掉 lib 前缀，方便 Dart 侧 DynamicLibrary.open()
set_target_properties(omni_game_native PROPERTIES
    OUTPUT_NAME "omni_game_native"
    PREFIX      ""
)

# 安装目标（供 flutter build 时引用）
install(TARGETS omni_game_native
    LIBRARY DESTINATION lib
    RUNTIME DESTINATION bin
)
