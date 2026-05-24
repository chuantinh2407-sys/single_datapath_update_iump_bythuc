`timescale 1ns / 1ps
`include "mips_defs.sv"

module mips_regfile (
    input  logic        clk_i,
    
    input  logic [31:0] instr_i,
    input  logic        regwrite_i,
    input  logic        regdst_i,
    input  logic [31:0] wd3_i,
    
    output logic [31:0] rd1_o,
    output logic [31:0] rd2_o
);

    logic [4:0]  wa3_w;
    logic [31:0] rf_q [0:31];
    
    initial begin
        for (int i = 0; i < 32; i = i + 1) begin
            rf_q[i] = 32'b0;
        end
    end

    assign wa3_w = regdst_i ? instr_i[15:11] : instr_i[20:16];

    always_ff @(posedge clk_i) begin
        if (regwrite_i) begin
            if (wa3_w != 5'b0) begin
                rf_q[wa3_w] <= wd3_i;
            end
        end
    end

    assign rd1_o = (instr_i[25:21] != 5'b0) ? rf_q[instr_i[25:21]] : 32'b0;
    assign rd2_o = (instr_i[20:16] != 5'b0) ? rf_q[instr_i[20:16]] : 32'b0;

endmodule