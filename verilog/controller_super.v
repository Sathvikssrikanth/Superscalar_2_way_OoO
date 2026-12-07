module controller_super (
    input        clk,
    input        rst,
    input  [15:0] instr1,
    input  [15:0] instr2,
    output [2:0]  A1_1,
    output [2:0]  A2_1,
    output [2:0]  A3_1,
    output [15:0] imm_1,
    output [1:0]  pc_src_1,
    output        pc_en_1,
    output        stall_1,
    output [4:0]  alu_control_1,
    output        mem_write_1,
    output        flag_lw_1,
    output        flag_sw_1,
    output [2:0]  A1_2,
    output [2:0]  A2_2,
    output [2:0]  A3_2,
    output [15:0] imm_2,
    output [1:0]  pc_src_2,
    output        pc_en_2,
    output        stall_2,
    output [4:0]  alu_control_2,
    output        mem_write_2,
    output        flag_lw_2,
    output        flag_sw_2,
    output        dep1,
    output        dep2,
    output        dep3,
    output        dep4,
    output        dep5,
    output        dep6,
    output        dep7,
    output        dep8,
    output        dep9,
    input [15:0] pc1_in,
    input [15:0] pc2_in,
    output [15:0] pc1_out,
    output [15:0] pc2_out
);

wire [2:0]  w_A1_1;
wire [2:0]  w_A2_1;
wire [2:0]  w_A3_1;
wire [15:0] w_imm_1;
wire [1:0]  w_pc_src_1;
wire        w_pc_en_1;
wire        w_stall_1;
wire [4:0]  w_alu_control_1;
wire        w_mem_write_1;
wire [2:0]  w_A1_2;
wire [2:0]  w_A2_2;
wire [2:0]  w_A3_2;
wire [15:0] w_imm_2;
wire [1:0]  w_pc_src_2;
wire        w_pc_en_2;
wire        w_stall_2;
wire [4:0]  w_alu_control_2;
wire        w_mem_write_2;

decoder d1 (
    .instr1        (instr1),
    .instr2        (instr2),
    .A1_1          (w_A1_1),
    .A2_1          (w_A2_1),
    .A3_1          (w_A3_1),
    .imm_1         (w_imm_1),
    .pc_src_1      (w_pc_src_1),
    .pc_en_1       (w_pc_en_1),
    .stall_1       (w_stall_1),
    .alu_control_1 (w_alu_control_1),
    .mem_write_1   (w_mem_write_1),
    .A1_2          (w_A1_2),
    .A2_2          (w_A2_2),
    .A3_2          (w_A3_2),
    .imm_2         (w_imm_2),
    .pc_src_2      (w_pc_src_2),
    .pc_en_2       (w_pc_en_2),
    .stall_2       (w_stall_2),
    .alu_control_2 (w_alu_control_2),
    .mem_write_2   (w_mem_write_2),
    .dep1          (dep1),
    .dep2          (dep2),
    .dep3          (dep3),
    .dep4          (dep4),
    .dep5          (dep5),
    .dep6          (dep6),
    .dep7          (dep7),
    .dep8          (dep8),
    .dep9          (dep9)
);

decoder_extend_super d2 (
    .clk              (clk),
    .rst              (rst),
    .instr1           (instr1),
    .instr2           (instr2),
    .A1_1_in          (w_A1_1),
    .A2_1_in          (w_A2_1),
    .A3_1_in          (w_A3_1),
    .imm_1_in         (w_imm_1),
    .pc_src_1_in      (w_pc_src_1),
    .pc_en_1_in       (w_pc_en_1),
    .stall_1_in       (w_stall_1),
    .alu_control_1_in (w_alu_control_1),
    .mem_write_1_in   (w_mem_write_1),
    .A1_2_in          (w_A1_2),
    .A2_2_in          (w_A2_2),
    .A3_2_in          (w_A3_2),
    .imm_2_in         (w_imm_2),
    .pc_src_2_in      (w_pc_src_2),
    .pc_en_2_in       (w_pc_en_2),
    .stall_2_in       (w_stall_2),
    .alu_control_2_in (w_alu_control_2),
    .mem_write_2_in   (w_mem_write_2),
    .A1_1             (A1_1),
    .A2_1             (A2_1),
    .A3_1             (A3_1),
    .imm_1            (imm_1),
    .pc_src_1         (pc_src_1),
    .pc_en_1          (pc_en_1),
    .stall_1          (stall_1),
    .alu_control_1    (alu_control_1),
    .mem_write_1      (mem_write_1),
    .flag_lw_1        (flag_lw_1),
    .flag_sw_1        (flag_sw_1),
    .A1_2             (A1_2),
    .A2_2             (A2_2),
    .A3_2             (A3_2),
    .imm_2            (imm_2),
    .pc_src_2         (pc_src_2),
    .pc_en_2          (pc_en_2),
    .stall_2          (stall_2),
    .alu_control_2    (alu_control_2),
    .mem_write_2      (mem_write_2),
    .flag_lw_2        (flag_lw_2),
    .flag_sw_2        (flag_sw_2),
    .pc1_in              (pc1_in),
    .pc2_in               (pc2_in),
    .pc1_out (pc1_out),
    .pc2_out(pc2_out)
);

endmodule
