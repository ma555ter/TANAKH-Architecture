# TANAKH OS

Minimal operating system kernel on TANAKH Architecture.

## Components

- **Scheduler**: Mobius tape, 504 ticks, 8 tracks, pivots 0xE7/0x7E/0x99
- **ISA**: 16 opcodes, registers PC, AR, DR, IR, FLAGS
- **Bus**: 3 cycles, 24 bits, 8 signals
- **Memory**: 768 bytes = 256 triads x 3 bytes
- **Interrupts**: pivots as IRQ

## Build

```bash
make