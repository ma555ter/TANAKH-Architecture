#include <immintrin.h>
#include <stdint.h>
#include <stdio.h>

#define SECTOR_SIZE 768
#define TRIAD_COUNT 256

static inline void simd_scan_sector(const uint8_t *sector, uint8_t *out_mask) {
#ifdef __AVX2__
    __m256i acc = _mm256_setzero_si256();
    for (int i = 0; i < SECTOR_SIZE; i += 32) {
        __m256i v = _mm256_loadu_si256((const __m256i *)(sector + i));
        acc = _mm256_xor_si256(acc, v);
    }
    _mm256_storeu_si256((__m256i *)out_mask, acc);
#else
    uint8_t acc = 0;
    for (int i = 0; i < SECTOR_SIZE; i++) acc ^= sector[i];
    out_mask[0] = acc;
#endif
}

int main() {
    uint8_t sector[SECTOR_SIZE];
    uint8_t mask[32];
    for (int i = 0; i < SECTOR_SIZE; i++) sector[i] = (uint8_t)(i & 0xFF);
    simd_scan_sector(sector, mask);
    printf("Scan mask: %02x%02x%02x%02x...\n", mask[0], mask[1], mask[2], mask[3]);
    return 0;
}
