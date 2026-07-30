#pragma once

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief 洗牌：生成 board_size 张卡片的 pattern 序列（每个 pattern 出现两次）。
 *
 * @param board_size  总卡片数（必须为偶数，通常为 16）
 * @param out_patterns 输出 buffer，调用方负责分配（大小 >= board_size）
 * @param seed        随机种子（0 = 使用系统随机）
 * @return 0 成功，-1 参数错误
 */
int32_t omnigame_shuffle(int32_t board_size, int32_t* out_patterns, int64_t seed);

/**
 * @brief 配对判断：两张卡片的 pattern 是否相同。
 *
 * @param pattern_a  卡片 A 的 pattern
 * @param pattern_b  卡片 B 的 pattern
 * @return 1 匹配，0 不匹配，-1 无效参数
 */
int32_t omnigame_check_match(int32_t pattern_a, int32_t pattern_b);

/**
 * @brief 返回版本字符串（用于健康检查）。
 */
const char* omnigame_version(void);

#ifdef __cplusplus
}
#endif
