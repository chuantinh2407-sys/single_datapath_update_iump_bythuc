`timescale 1ns / 1ps
`include "mips_defs.sv"

module mips_fetch (
     input  logic        clk_i
    ,input  logic        rst_i
    
    ,input  logic [31:0] pc_branch_i
    ,input  logic        pc_src_i
    
    ,output logic [31:0] pc_o
    ,output logic [31:0] pc_plus4_o
);

    logic [31:0] pc_q;
    logic [31:0] pc_r;

    assign pc_o        = pc_q;
    assign pc_plus4_o  = pc_q + 32'd4;

    always_comb begin
        if (pc_src_i) begin
            pc_r = pc_branch_i;
        end else begin
            pc_r = pc_q + 32'd4;
        end
    end

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            pc_q <= 32'b0;
        end else begin
            pc_q <= pc_r;
        end
    end

endmodule