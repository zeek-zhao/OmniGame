#include "omnigame/game_engine.h"

#include <algorithm>
#include <cstring>
#include <random>
#include <vector>

static constexpr const char* kVersion = "0.3.0";

extern "C" {

const char* omnigame_version(void) {
    return kVersion;
}

int32_t omnigame_shuffle(int32_t board_size, int32_t* out_patterns, int64_t seed) {
    if (board_size <= 0 || board_size % 2 != 0 || out_patterns == nullptr) {
        return -1;
    }

    const int32_t pair_count = board_size / 2;

    // 生成 pair_count 对 pattern（每个 0..pair_count-1 出现两次）
    std::vector<int32_t> patterns;
    patterns.reserve(board_size);
    for (int32_t i = 0; i < pair_count; ++i) {
        patterns.push_back(i);
        patterns.push_back(i);
    }

    // Fisher-Yates 原地洗牌
    std::mt19937_64 rng(seed != 0 ? static_cast<uint64_t>(seed)
                                  : std::random_device{}());
    for (int32_t i = board_size - 1; i > 0; --i) {
        std::uniform_int_distribution<int32_t> dist(0, i);
        const int32_t j = dist(rng);
        std::swap(patterns[i], patterns[j]);
    }

    std::memcpy(out_patterns, patterns.data(), sizeof(int32_t) * board_size);
    return 0;
}

int32_t omnigame_check_match(int32_t pattern_a, int32_t pattern_b) {
    if (pattern_a < 0 || pattern_b < 0) {
        return -1;
    }
    return (pattern_a == pattern_b) ? 1 : 0;
}

} // extern "C"
