`timescale 1ns / 1ps
`include "mips_defs.sv"

module mips_decode (
    input  logic [31:0]       instr_i,
    output control_signals_t  ctrl_o
);

    logic [5:0] op_w;
    logic [5:0] funct_w;
    logic [1:0] aluop_r;

    assign op_w    = instr_i[31:26];
    assign funct_w = instr_i[5:0];

    always_comb begin
        ctrl_o.regwrite = 1'b0;
        ctrl_o.regdst   = 1'b0;
        ctrl_o.alusrc   = 1'b0;
        ctrl_o.branch   = 1'b0;
        ctrl_o.memwrite = 1'b0;
        ctrl_o.memtoreg = 1'b0;
        aluop_r         = 2'b00;

        case (op_w)
            `OP_R_TYPE: begin
                ctrl_o.regwrite = 1'b1;
                ctrl_o.regdst   = 1'b1;
                aluop_r         = 2'b10;
            end
            `OP_LW: begin
                ctrl_o.regwrite = 1'b1;
                ctrl_o.alusrc   = 1'b1;
                ctrl_o.memtoreg = 1'b1;
                aluop_r         = 2'b00;
            end
            `OP_SW: begin
                ctrl_o.alusrc   = 1'b1;
                ctrl_o.memwrite = 1'b1;
                aluop_r         = 2'b00;
            end
            `OP_BEQ: begin
                ctrl_o.branch   = 1'b1;
                aluop_r         = 2'b01;
            end
            
            6'b001000: begin
                ctrl_o.regwrite = 1'b1; 
                ctrl_o.alusrc   = 1'b1; 
                ctrl_o.regdst   = 1'b0; 
                aluop_r         = 2'b00; 
            end
            default: ;
        endcase
    end

    always_comb begin
        case (aluop_r)
            2'b00: ctrl_o.alucontrol = ALU_ADD;
            2'b01: ctrl_o.alucontrol = ALU_SUB;
            2'b10: begin
                case (funct_w)
                    `FUNCT_ADD: ctrl_o.alucontrol = ALU_ADD;
                    `FUNCT_SUB: ctrl_o.alucontrol = ALU_SUB;
                    `FUNCT_AND: ctrl_o.alucontrol = ALU_AND;
                    `FUNCT_OR:  ctrl_o.alucontrol = ALU_OR;
                    `FUNCT_SLT: ctrl_o.alucontrol = ALU_SLT;
                    default:    ctrl_o.alucontrol = ALU_ADD;
                endcase
            end
            default: ctrl_o.alucontrol = ALU_ADD;
        endcase
    end

endmodule