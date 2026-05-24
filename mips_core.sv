`timescale 1ns / 1ps
`include "mips_defs.sv"

module mips_core (
    input  logic        clk_i,
    input  logic        rst_i,
    
    output logic [31:0] imem_pc_o,
    input  logic [31:0] imem_instr_i,
    
    output logic [31:0] dmem_addr_o,
    output logic [31:0] dmem_wdata_o,
    output control_signals_t ctrl_o,
    input  logic [31:0] writeback_res_i
);

    control_signals_t ctrl;
    
    logic [31:0] pc_plus4_w;
    logic [31:0] pc_branch_w;
    logic        pc_src_w;
    
    logic [31:0] rd1_w;
    logic [31:0] rd2_w;

    assign ctrl_o = ctrl;

    mips_fetch u_fetch (
        .clk_i        (clk_i),
        .rst_i        (rst_i),
        .pc_branch_i  (pc_branch_w),
        .pc_src_i     (pc_src_w),
        .pc_o         (imem_pc_o),
        .pc_plus4_o   (pc_plus4_w)
    );

    mips_decode u_decode (
        .instr_i      (imem_instr_i),
        .ctrl_o       (ctrl)
    );

    mips_regfile u_regfile (
        .clk_i        (clk_i),
        .instr_i      (imem_instr_i),
        .regwrite_i   (ctrl.regwrite),
        .regdst_i     (ctrl.regdst),
        .wd3_i        (writeback_res_i),
        .rd1_o        (rd1_w),
        .rd2_o        (rd2_w)
    );

    mips_exec u_exec (
        .ctrl_i       (ctrl),
        .pc_plus4_i   (pc_plus4_w),
        .imm_i        (imem_instr_i[15:0]),
        .rd1_i        (rd1_w),
        .rd2_i        (rd2_w),
        .alu_result_o (dmem_addr_o),
        .write_data_o (dmem_wdata_o),
        .pc_branch_o  (pc_branch_w),
        .pc_src_o     (pc_src_w)
    );

endmodule