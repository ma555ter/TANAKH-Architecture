# TANAKH Architecture

**Triadic Associative Neural Architecture for Knowledge & Holography**

> *These violent delights have violent ends* © Shakespeare
> *Data · Laws · Connection — the touch of the breath of silence*

## About

TANAKH Architecture is a deterministic trust machine for financial operations:
- **Monolith of Data** (Torah) — `cell.json`, a primitive in two spaces.
- **Code of Laws** (Neviim) — `mobius_tape`, processor, 504 ticks.
- **Cartouche** (Ketuvim) — `fractal_triad_db`, memory, 253-ary hierarchy.

## Status

- **M1** (ISA + bus) — **DONE**
- **M2** (R1 demo on FPGA) — **DONE**
- **M3–M5** — **PLANNED**

## Structure

- `rtl/` — RTL modules of M2 (ISA decoder, bus controller, triad memory, top-level)
- `simd/` — SIMD filter (AVX2 for iMac)
- `tb/` — testbenches
- `docs/` — roadmap, KPI, risks

## KPI (M2)

| KPI | Target | Actual | Status |
|---|---|---|---|
| READ latency | ≤4 cycles | 4 | PASS |
| WRITE latency | ≤4 cycles | 4 | PASS |
| REIFY latency | ≤260 cycles | 260 | PASS |
| IRQ latency | ≤1 cycle | 1 | PASS |
| Pivots coverage | 3/3 | 3/3 | PASS |
| Errors | 0 | 0 | PASS |
| 504 ticks | 504 | 504 | PASS |

## License

MIT
