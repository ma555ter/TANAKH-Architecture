# TANAKH OS

Minimal operating system kernel on TANAKH Architecture.

## Components

- **Scheduler**: Mobius tape, 504 ticks, 8 tracks, pivots 0xE7/0x7E/0x99
- **ISA**: 16 opcodes, registers PC, AR, DR, IR, FLAGS
- **Bus**: 3 cycles, 24 bits, 8 signals
- **Memory**: hierarchical L0-L3 (253^L nodes)
- **Syscalls**: 16 opcodes (ISA)
- **Context switch**: PC, AR, DR, FLAGS

## Memory hierarchy

| Level | Capacity | Memory | Application |
|---|---|---|---|
| L0 | 253 nodes | 768 B | Embedded OS |
| L1 | 64,009 nodes | ~192 KB | Personal OS |
| L2 | 16.2M nodes | ~48.5 MB | Server OS |
| L3 | 4.1B nodes | ~12.2 GB | Data center |

## Address formula

`Addr_global(L, path) = sum_{d=0}^{L} (idx_d * 253^{L-d})`

## Build

```bash
make
```

## Run

```bash
make run
```

## Exit code

Expected: 0

## License

MIT

## Network

- **Packet**: 24 bits (S, P, O)
- **Transfer**: 3 cycles (T0, T1, T2)
- **Protocol**: T0 (source), T1 (type), T2 (data)
- **ACK**: T3 (acknowledge)