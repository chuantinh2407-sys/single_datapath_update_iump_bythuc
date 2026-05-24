`ifndef MIPS_DEFS_SV
`define MIPS_DEFS_SV

`define OP_R_TYPE      6'b000000
`define OP_LW          6'b100011
`define OP_SW          6'b101011
`define OP_BEQ         6'b000100

`define FUNCT_ADD      6'b100000
`define FUNCT_SUB      6'b100010
`define FUNCT_AND      6'b100100
`define FUNCT_OR       6'b100101
`define FUNCT_SLT      6'b101010

typedef enum logic [2:0] {
    ALU_AND = 3'b000,
    ALU_OR  = 3'b001,
    ALU_ADD = 3'b010,
    ALU_SUB = 3'b110,
    ALU_SLT = 3'b111
} alu_op_t;

typedef struct packed {
    logic       regwrite;
    logic       regdst;
    logic       alusrc;
    alu_op_t    alucontrol;
    logic       memwrite;
    logic       memtoreg;
    logic       branch;
} control_signals_t;

`endif