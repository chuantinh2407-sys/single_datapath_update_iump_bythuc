`timescale 1ns / 1ps
`include "mips_defs.sv"

module mips_memory (
    input  logic        clk_i,
    input  control_signals_t ctrl_i,          
    
    input  logic [31:0]      imem_pc_i,      
    output logic [31:0]      imem_instr_o,     
   
    input  logic [31:0]      dmem_addr_i,     
    input  logic [31:0]      dmem_wdata_i,  
    output logic [31:0]      writeback_res_o  
);

    // =========================================================================
    // 1. KHAI BÁO CÁC MẢNG BỘ NHỚ VẬT LÝ NỘI BỘ
    // =========================================================================
    logic [31:0] rom_mem [0:63]; 
    logic [31:0] ram_mem [0:63];  
    logic [31:0] ram_rdata_w;

    initial begin
        $readmemh("imem_data.mem", rom_mem);
        $readmemh("dmem_data.mem", ram_mem);
    end

    // =========================================================================
    // 2. KHỐI INSTRUCTION MEMORY (Đọc tổ hợp bất đồng bộ)
    // =========================================================================
    assign imem_instr_o = rom_mem[imem_pc_i[31:2]];

    // =========================================================================
    // 3. KHỐI DATA MEMORY (Ghi tuần tự theo cạnh lên Clock)
    // =========================================================================
    always_ff @(posedge clk_i) begin
        if (ctrl_i.memwrite) begin
            ram_mem[dmem_addr_i[31:2]] <= dmem_wdata_i;
        end
    end
  
    assign ram_rdata_w = ram_mem[dmem_addr_i[31:2]];
    // =========================================================================
    // 4. BỘ MUX 2:1 CHỌN DỮ LIỆU HỒI TIẾP (MEMTOREG)
    // =========================================================================
    assign writeback_res_o = ctrl_i.memtoreg ? ram_rdata_w : dmem_addr_i;

endmodule