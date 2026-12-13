// defs.inc - Shared constants & ISA definitions for BitLang

// macOS ARM64 BSD syscall numbers
.equ SYS_EXIT,  1
.equ SYS_READ,  3
.equ SYS_WRITE, 4
.equ SYS_OPEN,  5
.equ SYS_CLOSE, 6

.equ O_RDONLY,             0x0000
.equ O_WRONLY_CREAT_TRUNC, 0x0601

// Scalar & Control Opcodes
.equ OP_SET_IMM, 0x01
.equ OP_MOV_REG, 0x02
.equ OP_ADD_REG, 0x03
.equ OP_ADD_IMM, 0x04
.equ OP_SUB_REG, 0x05
.equ OP_SUB_IMM, 0x06
.equ OP_MUL_REG, 0x07
.equ OP_JMP,     0x08
.equ OP_JNZ,     0x09
.equ OP_OUT_DEC, 0x0A
.equ OP_OUT_BIN, 0x0B
.equ OP_PUSH,    0x0C
.equ OP_POP,     0x0D
.equ OP_CALL,    0x0E
.equ OP_RET,     0x0F

// AI / ARM64 NEON SIMD / Binary NN Opcodes
.equ OP_VFILL,   0x10
.equ OP_VSET,    0x11
.equ OP_VADD,    0x12
.equ OP_VMUL,    0x13
.equ OP_VRELU,   0x14
.equ OP_VDOT,    0x15
.equ OP_VOUT,    0x16
.equ OP_XOR_REG, 0x17
.equ OP_POPCNT,  0x18
.equ OP_VMAX,    0x19

// High-Level Variable & Comparison Opcodes
.equ OP_LOAD_VAR,  0x1A
.equ OP_STORE_VAR, 0x1B
.equ OP_JFALSE,    0x1C
.equ OP_CMP_LT,    0x1D
.equ OP_CMP_LE,    0x1E
.equ OP_CMP_GT,    0x1F
.equ OP_CMP_GE,    0x20
.equ OP_CMP_EQ,    0x21
.equ OP_CMP_NE,    0x22
.equ OP_DIV_REG,   0x23
.equ OP_VSUM,      0x24
.equ OP_MOD_REG,   0x25
.equ OP_OUT_STR,   0x26
.equ OP_AND_REG,   0x27
.equ OP_OR_REG,    0x28
.equ OP_ARR_GET,   0x29
.equ OP_ARR_SET,   0x2A

.equ OP_HLT,     0xFF

.equ MAX_INSNS,  256
.equ MAX_LABELS, 64
