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
.equ OP_SHL_REG,   0x2B
.equ OP_SHR_REG,   0x2C
.equ OP_ABS,       0x2D
.equ OP_SQRT,      0x2E
.equ OP_RAND,      0x2F
.equ OP_NEG,       0x30
.equ OP_NOT,       0x31
.equ OP_CLZ,       0x32
.equ OP_RBIT,      0x33
.equ OP_MIN2,      0x34
.equ OP_MAX2,      0x35
.equ OP_POW,       0x36
.equ OP_VSUB,      0x37
.equ OP_VMIN,      0x38
.equ OP_VABS,      0x39
.equ OP_VNEG,      0x3A
.equ OP_VSCALE,    0x3B
.equ OP_VCLAMP,    0x3C
.equ OP_OUT_HEX,   0x3D
.equ OP_ASSERT,    0x3E
.equ OP_GCD,       0x3F
.equ OP_LCM,       0x40
.equ OP_FACT,      0x41
.equ OP_FIB,       0x42
.equ OP_SIGN,      0x43
.equ OP_CLOCK,     0x44
.equ OP_VARGMAX,   0x45
.equ OP_VARGMIN,   0x46
.equ OP_VGET,      0x47
.equ OP_VDIST2,    0x48
.equ OP_VDIST1,    0x49
.equ OP_VLRELU,    0x4A
.equ OP_VEMIN,     0x4B
.equ OP_VEMAX,     0x4C
.equ OP_VSHR,      0x4D
.equ OP_VSHL,      0x4E
.equ OP_VABD,      0x4F
.equ OP_VNORM1,    0x50
.equ OP_VRELU6,    0x51
.equ OP_VNORM2,    0x52
.equ OP_VSIGN,     0x53
.equ OP_VSQ,       0x54
.equ OP_VAND,      0x55
.equ OP_VOR,       0x56
.equ OP_VXOR,      0x57
.equ OP_VPOPCNT,   0x58
.equ OP_VNOT,      0x59
.equ OP_VHARDSIG,  0x5A
.equ OP_VMEAN,     0x5B
.equ OP_VAVG,      0x5C
.equ OP_VMOV,      0x5D
.equ OP_VMLA,      0x5E
.equ OP_VMLS,      0x5F
.equ OP_VHARDSWISH, 0x60
.equ OP_FOPEN,     0x61
.equ OP_FREAD_VEC, 0x62
.equ OP_FCLOSE,    0x63

.equ OP_HLT,     0xFF

.equ MAX_INSNS,  2048
.equ MAX_LABELS, 256
