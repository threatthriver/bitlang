# BitLang

**BitLang** is a minimal, AI-optimized programming language whose **two-pass compiler, high-level parser, interactive REPL, and binary VM are written 100% in ARM64 (Apple Silicon / macOS) assembly**. It compiles `.bit` source files directly into **32-bit binary instructions** (`out.bin`) and executes them using **ARM64 NEON SIMD** hardware acceleration.

- **Documentation Website:** https://threatthriver.github.io/bitlang/ (also available in [docs/index.html](docs/index.html))
- **Repository:** https://github.com/threatthriver/bitlang

## Features
- **Zero-dependency ARM64 Assembly compiler & VM** (`bitc.s`) using raw macOS BSD syscalls.
- **32-bit fixed-width binary ISA:** `[31:24] opcode | [23:16] dst | [15:0] operand`.
- **Scalar & Control Flow:** `r0`–`r7` (64-bit signed registers), `set`, `mov`, `add`, `sub`, `mul`, `jmp`, `jnz`, `out`, `bin`, `hlt`.
- **AI & NEON SIMD Acceleration:** `v0`–`v3` (128-bit NEON vector registers, 4× 32-bit signed lanes):
  - `vfill` / `vset` — Load or broadcast tensor lanes
  - `vadd` / `vmul` — 4-lane parallel NEON arithmetic
  - `vrelu` / `vlrelu` — Hardware ReLU (`smax.4s`) & quantized Leaky ReLU (`sshl` + `bsl`)
  - `vemin` / `vemax` — Element-wise NEON vector min/max (`smin.4s` / `smax.4s`)
  - `vshl` / `vshr` — 4-lane NEON left shift & arithmetic right shift (`sshl.4s`)
  - `vabd` — Element-wise 4-lane NEON absolute difference (`sabd.4s`)
  - `vnorm1` — Hardware 4-lane L1 norm (`abs.4s` + `addv`)
  - `vrelu6` — Hardware MobileNet ReLU6 (`clamp(x, 0, 6)` via `smax.4s`/`smin.4s`)
  - `vnorm2` — Hardware 4-lane squared L2 norm (`mul.4s` + `addv`)
  - `vsign` — Element-wise 4-lane NEON ternary signum (`-1`, `0`, `+1`)
  - `vsq` — Element-wise 4-lane NEON square (`mul.4s`)
  - `vand` / `vor` / `vxor` — 128-bit NEON bitwise AND / OR / XOR (`and.16b` / `orr.16b` / `eor.16b`)
  - `vpopcnt` — Hardware 128-bit NEON population count (`cnt.16b` + `uaddlv`)
  - `vnot` — 128-bit NEON bitwise NOT (`mvn.16b`)
  - `vhardsig` — Quantized Hard-Sigmoid (`clamp(x + 3, 0, 6)`)
  - `vmean` — Hardware 4-lane arithmetic mean (`addv` + `asr #2`) for Global Average Pooling
  - `vavg` — Element-wise 4-lane NEON signed halving add (`shadd.4s`)
  - `vmov` — 128-bit NEON vector register copy (`vX = vY`) for residual skip-connections
  - `vmla` / `vmls` — 4-lane NEON Fused Multiply-Add (`mla.4s`) & Multiply-Subtract (`mls.4s`)
  - `vhardswish` — Quantized MobileNetV3 Hard-Swish (`x * clamp(x + 3, 0, 6)`)
  - `vdot` — Hardware 4-lane dot product (`mul.4s` + `addv`)
  - `vmax` / `vsum` — Hardware 4-lane max & sum pooling (`smaxv` / `addv`)
  - `vargmax` / `vargmin` — Hardware 4-lane NEON argmax/argmin index (`0..3`)
  - `vget` — Extract an individual 32-bit signed lane (`0..3`) from a NEON vector
  - `vdist1` / `vdist2` — Hardware 4-lane L1 (Manhattan) & squared L2 (Euclidean) distance
  - `vout` — Print 4-lane vector
- **1-Bit Binary Neural Network Ops:** `xor` (`eor`) and hardware NEON `popcnt` (`cnt.8b` + `addv`).
- **Streaming O(1)-RAM CSV & Telemetry File I/O:** `open_data()`, `read_vec(v)`, `close_data` stream multi-gigabyte CSV/numeric files in a fixed 64 KB buffer with ARM64 NEON SIMD analytics (`./bitc examples/csv_analyzer.bit examples/sample_metrics.csv`).

## Project Structure

```text
bitlang/
├── Makefile             # Build, test, and clean targets
├── README.md
├── LICENSE
├── src/
│   ├── defs.inc         # Shared syscall numbers, opcodes & constants
│   ├── main.s           # Entry point, file I/O & shared buffers
│   ├── compiler.s       # Two-pass assembler & 32-bit binary emitter
│   ├── hl.s             # High-level compiler (let, fn, if, while, vec, relu, dot, print)
│   ├── vm.s             # 32-bit binary VM with ARM64 NEON SIMD & stack
│   ├── repl.s           # Interactive BitLang REPL
│   └── utils.s          # String, parsing, label lookup & print helpers
└── examples/
    ├── modern.bit       # High-level BitLang v3 demo (fn, while, if, vec, relu, dot)
    ├── argmax_demo.bit  # NEON argmax() & argmin() 4-class classifier demo
    ├── knn_vget_demo.bit# NEON vdist2() L2 distance & vget() lane extraction demo
    ├── tinyml_ai.bit    # TinyML quantized Leaky ReLU, vemin/vemax, L1/L2 & argmax demo
    ├── quantized_simd_demo.bit # Quantized vshl/vshr, vabd & vnorm1 NEON demo
    ├── mobilenet_ai_demo.bit # MobileNet ReLU6, vsign, vsq & vnorm2 NEON demo
    ├── bnn_simd_demo.bit # 128-bit NEON vand, vor, vxor & vpopcnt BNN demo
    ├── gap_hardsig_demo.bit # Hard-Sigmoid, GAP vmean, vavg & 128-bit vnot demo
    ├── fused_mac_demo.bit # MobileNetV3 Hard-Swish, NEON vmla/vmls & vmov skip-connection demo
    ├── neural_layer.bit # 2-neuron ReLU classifier using NEON dot products
    ├── tensor_pool.bit  # Residual bias, gating, ReLU & NEON max/sum pooling demo
    ├── demo.bit         # Low-level Fibonacci sequence example
    ├── func_demo.bit    # Low-level stack & subroutine call/ret example
    └── ai_demo.bit      # Low-level NEON ReLU, dot product & 1-bit Binary NN demo
```

## High-Level Syntax (BitLang v3)

```text
fn square(n) {
    return n * n
}

let x = 6
print square(x)          // 36

let i = 1
let sum = 0
while i <= 5 {
    sum = sum + i
    i = i + 1
}
if sum == 15 {
    print sum            // 15
}

vec inputs = [10, -4, 7, -9]
vec weights = [2, 5, 3, 1]
vec bias = [1, 0, -2, 0]
vadd inputs, bias
relu inputs
print inputs             // [11, 0, 5, 0]
let score = dot(inputs, weights)
let peak = max(inputs)   // 11 (NEON smaxv)
let total = sum(inputs)  // 16 (NEON addv)
let cls = argmax(inputs) // 0 (NEON smaxv + cmeq)
print score              // 37
```

## Quick Start (macOS Apple Silicon)

You can build directly with `clang -arch arm64 -o bitc src/*.s` (or use `make` as a shorthand):

```bash
# Build bitc
clang -arch arm64 -o bitc src/*.s

# 1. Compile & run a .bit program (also emits out.bin)
./bitc examples/ai_demo.bit

# 2. Execute a pre-compiled 32-bit binary directly
./bitc -r out.bin

# 3. Launch the interactive REPL
./bitc
```

## Instruction Set Reference

| Instruction | Example | Description |
| :--- | :--- | :--- |
| `set rX imm` | `set r0 42` | Load signed 16-bit immediate into `rX` |
| `mov rX rY` | `mov r1 r0` | Copy `rY` to `rX` |
| `add rX rY\|imm` | `add r0 r1` | Add register or immediate to `rX` |
| `sub rX rY\|imm` | `sub r2 1` | Subtract register or immediate from `rX` |
| `mul rX rY` | `mul r0 r1` | Multiply `rX` by `rY` |
| `jmp label` | `jmp loop` | Unconditional jump |
| `jnz rX label` | `jnz r2 loop` | Jump if `rX != 0` |
| `out rX` | `out r0` | Print `rX` in signed decimal |
| `bin rX` | `bin r0` | Print `rX` in 32-bit binary |
| `push rX` | `push r1` | Push `rX` onto the 64-bit VM stack |
| `pop rX` | `pop r1` | Pop top of stack into `rX` |
| `call label` | `call fn` | Push return address and jump to `label` |
| `ret` | `ret` | Return from subroutine |
| `vfill vX imm` | `vfill v0 1` | Broadcast `imm` to all 4 lanes of `vX` |
| `vset vX lane imm` | `vset v0 1 -4` | Set lane `0..3` of `vX` |
| `vadd vX vY` | `vadd v0 v1` | 4-lane parallel vector addition |
| `vmul vX vY` | `vmul v0 v1` | 4-lane parallel vector multiplication |
| `vrelu vX` | `vrelu v0` | Hardware ReLU (`max(vX, 0)`) |
| `vdot rX vY vZ` | `vdot r0 v0 v1` | Hardware 4-lane dot product into `rX` |
| `vmax rX vY` | `vmax r0 v0` | Hardware 4-lane horizontal max (`smaxv`) into `rX` |
| `vsum rX vY` | `vsum r0 v0` | Hardware 4-lane horizontal sum (`addv`) into `rX` |
| `vargmax rX vY` | `vargmax r0 v0` | Hardware 4-lane argmax index (`0..3`) into `rX` |
| `vargmin rX vY` | `vargmin r0 v0` | Hardware 4-lane argmin index (`0..3`) into `rX` |
| `vget rX vY lane` | `vget r0 v0 2` | Extract lane `0..3` of `vY` into `rX` |
| `vdist1 rX vY vZ` | `vdist1 r0 v0 v1` | Hardware 4-lane L1 (Manhattan) distance into `rX` |
| `vdist2 rX vY vZ` | `vdist2 r0 v0 v1` | Hardware 4-lane squared L2 distance into `rX` |
| `vlrelu vX shift` | `vlrelu v0 2` | Quantized Leaky ReLU (`x >= 0 ? x : x >> shift`) |
| `vemin vX vY` | `vemin v0 v1` | Element-wise NEON vector minimum (`smin.4s`) |
| `vemax vX vY` | `vemax v0 v1` | Element-wise NEON vector maximum (`smax.4s`) |
| `vshr vX shift` | `vshr v0 2` | Arithmetic right shift all 4 lanes by `shift` (`sshl.4s`) |
| `vshl vX shift` | `vshl v0 2` | Left shift all 4 lanes by `shift` (`sshl.4s`) |
| `vabd vX vY` | `vabd v0 v1` | Element-wise 4-lane absolute difference (`sabd.4s`) |
| `vnorm1 rX vY` | `vnorm1 r0 v0` | Hardware 4-lane L1 norm (`abs.4s` + `addv`) into `rX` |
| `vrelu6 vX` | `vrelu6 v0` | MobileNet ReLU6 (`clamp(x, 0, 6)`) via NEON `smax`/`smin` |
| `vnorm2 rX vY` | `vnorm2 r0 v0` | Hardware 4-lane squared L2 norm (`mul.4s` + `addv`) into `rX` |
| `vsign vX` | `vsign v0` | Element-wise 4-lane ternary signum (`-1`, `0`, `+1`) |
| `vsq vX` | `vsq v0` | Element-wise 4-lane NEON square (`mul.4s`) |
| `vand vX vY` | `vand v0 v1` | 128-bit NEON bitwise AND (`and.16b`) |
| `vor vX vY` | `vor v0 v1` | 128-bit NEON bitwise OR (`orr.16b`) |
| `vxor vX vY` | `vxor v0 v1` | 128-bit NEON bitwise XOR (`eor.16b`) |
| `vpopcnt rX vY` | `vpopcnt r0 v0` | Hardware 128-bit NEON population count (`cnt.16b` + `uaddlv`) into `rX` |
| `vnot vX` | `vnot v0` | 128-bit NEON bitwise NOT (`mvn.16b`) |
| `vhardsig vX` | `vhardsig v0` | Quantized Hard-Sigmoid (`clamp(x + 3, 0, 6)`) |
| `vmean rX vY` | `vmean r0 v0` | Hardware 4-lane arithmetic mean (`addv` + `asr #2`) into `rX` |
| `vavg vX vY` | `vavg v0 v1` | Element-wise 4-lane signed halving add (`shadd.4s`) |
| `fopen rX` | `fopen r0` | Open CLI data file (`argv[2]` / `argv[3]`) for 64 KB streaming |
| `fread_vec rX vY` | `fread_vec r0 v0` | Stream next CSV/numeric row (up to 4 ints) into `vY` |
| `fclose` | `fclose` | Close streaming data file |
| `vmov vX vY` | `vmov v0 v1` | Copy 128-bit NEON vector register `vY` into `vX` |
| `vmla vX vY vZ` | `vmla v0 v1 v2` | 4-lane NEON Fused Multiply-Add (`vX += vY * vZ` via `mla.4s`) |
| `vmls vX vY vZ` | `vmls v0 v1 v2` | 4-lane NEON Fused Multiply-Subtract (`vX -= vY * vZ` via `mls.4s`) |
| `vhardswish vX` | `vhardswish v0` | Quantized MobileNetV3 Hard-Swish (`x * clamp(x + 3, 0, 6)`) |
| `vout vX` | `vout v0` | Print all 4 lanes of `vX` |
| `xor rX rY` | `xor r1 r2` | Bitwise XOR |
| `popcnt rX rY` | `popcnt r3 r1` | Hardware bit population count |
| `hlt` | `hlt` | Halt execution |

## License

MIT License — see [LICENSE](LICENSE).
