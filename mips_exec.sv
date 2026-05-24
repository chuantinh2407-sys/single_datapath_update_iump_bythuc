`timescale 1ns / 1ps
`include "mips_defs.sv"

module mips_exec (
    input  control_signals_t ctrl_i,
    
    input  logic [31:0]      pc_plus4_i,
    input  logic [15:0]      imm_i,
    
    input  logic [31:0]      rd1_i,
    input  logic [31:0]      rd2_i,
    
    output logic [31:0]      alu_result_o,
    output logic [31:0]      write_data_o,
    output logic [31:0]      pc_branch_o,
    output logic              pc_src_o
);

    logic [31:0] signimm_w;
    logic [31:0] srcb_w;
    logic        alu_zero_w;

    assign signimm_w    = {{16{imm_i[15]}}, imm_i};
    assign pc_branch_o  = pc_plus4_i + {signimm_w[29:0], 2'b00};
    
    assign srcb_w       = ctrl_i.alusrc ? signimm_w : rd2_i;
    assign write_data_o = rd2_i;

    always_comb begin
        case (ctrl_i.alucontrol)
            ALU_AND: alu_result_o = rd1_i & srcb_w;
            ALU_OR:  alu_result_o = rd1_i | srcb_w;
            ALU_ADD: alu_result_o = rd1_i + srcb_w;
            ALU_SUB: alu_result_o = rd1_i - srcb_w;
            ALU_SLT: alu_result_o = (rd1_i < srcb_w) ? 32'b1 : 32'b0;
            default: alu_result_o = 32'b0;
        endcase
    end

    assign alu_zero_w = (alu_result_o == 32'b0);
    assign pc_src_o   = ctrl_i.branch & alu_zero_w;

endmodule