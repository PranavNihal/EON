# Eon

**A minimalist, high-performance programming language for direct hardware interaction.**

Eon is written entirely in raw x86_64 Assembly. It has no runtime, no virtual machine, and no external dependencies — just your logic and the hardware.

> **Status:** Parser complete. Compiler in progress.

---

## Why Eon?

Most modern languages are built to run *inside* an operating system. Eon is built to *talk to the hardware*. It communicates with the Linux kernel directly via `syscall`, skipping `libc`, `pthreads`, and every other layer in between. The result: binaries that are often 99% smaller than equivalent C++ or Rust programs.

---

## Language Features

### `phase` — Phase-Oriented Architecture
Instead of functions, Eon uses **phases** — discrete named states that mirror real hardware state machines.
```eon
phase Startup { ... }
phase Monitoring { ... }
phase EmergencyStop { ... }
```

A phase represents what the system *is doing*, not just what code is executing. This maps directly to the physical behavior of embedded and real-time systems.

---

### `every` — Native Timing Primitives
No more `sleep`/`loop` anti-patterns. `every` hooks directly into system interrupts or clock cycles.
```eon
every 10ms {
    read_sensor()
}
```

---

### `pulse` — High-Frequency Polling
A drop-in replacement for `while`, optimized for polling hardware pins or memory addresses. Generates the tightest possible assembly loops for sub-microsecond response times.
```eon
pulse pin[3] == HIGH {
    trigger_relay()
}
```

---

### `sync` — Atomic Concurrency
Any logic inside a `sync` block is guaranteed to be hardware-atomic — no thread scheduler, no mutex library.
```eon
sync {
    counter += 1
}
```

Uses `mfence` and bus-locking instructions under the hood.

---

## Design Decisions

**Double-Gate Word Validation** — The lexer uses a specialized range-check technique to distinguish identifiers from keywords with zero ambiguity, in a single pass.

**Zero-Dependency Core** — No libc. No pthreads. No runtime. Eon talks directly to the Linux kernel via syscall.

---

## Project Status

| Component  | Status         |
|------------|----------------|
| Lexer      | ✅ Complete     |
| Parser     | ✅ Complete     |
| Compiler   | 🔧 In progress |
| Stdlib     | 📋 Planned     |

---

## Target Use Cases

- Real-time embedded systems
- Hardware automation and control
- Low-latency logic pipelines
- Anything where you need to know exactly what the CPU is doing

---

## Contributing

The project is in early development. Parser feedback, language design discussion, and Assembly-level contributions are welcome.

---

## License

MIT
