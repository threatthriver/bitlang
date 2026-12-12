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

.equ OP_HLT,     0xFF

.equ MAX_INSNS,  256
.equ MAX_LABELS, 64
