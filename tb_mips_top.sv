`timescale 1ns / 1ps
`include "../rtl/core/mips_defs.sv"

module tb_mips_top;

    logic        clk;
    logic        rst;
    
    logic [31:0]      imem_pc;
    logic [31:0]      imem_instr;
    logic [31:0]      dmem_addr;
    logic [31:0]      dmem_wdata;
    control_signals_t ctrl_signals;
    logic [31:0]      writeback_res;

    // =========================================================================
    // 1. KẾT NỐI KHỐI VI XỬ LÝ MIPS CORE
    // =========================================================================
    mips_core u_mips_core (
        .clk_i           (clk),
        .rst_i           (rst),
        .imem_pc_o       (imem_pc),
        .imem_instr_i    (imem_instr),
        .dmem_addr_o     (dmem_addr),
        .dmem_wdata_o    (dmem_wdata),
        .ctrl_o          (ctrl_signals),
        .writeback_res_i (writeback_res)
    ); // Đóng ngoặc chuẩn cấu trúc ở đây

    // =========================================================================
    // 2. KẾT NỐI KHỐI BỘ NHỚ (ROM & RAM)
    // =========================================================================
    mips_memory u_mips_memory (
        .clk_i           (clk),
        .ctrl_i          (ctrl_signals),
        .imem_pc_i       (imem_pc),
        .imem_instr_o    (imem_instr),
        .dmem_addr_i     (dmem_addr),
        .dmem_wdata_i    (dmem_wdata),
        .writeback_res_o (writeback_res)
    );

    // =========================================================================
    // 3. ĐƯỜNG DÂY GIÁM SÁT NỘI BỘ (SỬA ĐƯỜNG DẪN THEO ĐÚNG INSTANCE)
    // =========================================================================
    // Kéo dây từ khối THỰC THI (u_exec)
    wire [31:0] tb_alu_src_a     = u_mips_core.u_exec.rd1_i;      
    wire [31:0] tb_alu_src_b     = u_mips_core.u_exec.srcb_w;     
    wire        tb_alu_zero      = u_mips_core.u_exec.alu_zero_w; 

    // Kéo dây từ khối TẬP THANH GHI (u_regfile)
    wire [4:0]  tb_rf_waddr      = u_mips_core.u_regfile.wa3_w;   
    wire [31:0] tb_rf_wdata      = u_mips_core.u_regfile.wd3_i;   
    wire [31:0] tb_reg_s0        = u_mips_core.u_regfile.rf_q[16]; // Thanh ghi $16
    wire [31:0] tb_reg_s1        = u_mips_core.u_regfile.rf_q[17]; // Thanh ghi $17

    // Kéo dây từ khối ĐIỀU KHIỂN (Thông qua biến nội bộ `ctrl` của mips_core)
    wire        tb_ctrl_regwrite = u_mips_core.ctrl.regwrite;
    wire        tb_ctrl_alusrc   = u_mips_core.ctrl.alusrc;
    wire        tb_ctrl_regdst   = u_mips_core.ctrl.regdst;

    // =========================================================================
    // 4. KHỞI TẠO XUNG CLOCK & RESET
    // =========================================================================
    initial begin
        clk = 0;
        forever #10 clk = ~clk; // Chu kỳ clock = 20ns
    end

    initial begin
        rst = 1;
        #25;
        rst = 0; // Hạ reset sau 25ns (đã ăn qua cạnh lên clock đầu tiên)
        
        #1000;
        $finish; // Chạy đủ 1000ns thì dừng mô phỏng
    end

endmodule