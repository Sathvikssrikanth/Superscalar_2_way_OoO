// Direct VHDL conversion of superscalar_top.v
// No functional changes; structural 1-to-1 mapping

// ===========================================================================
// Entity: superscalar_top
// ===========================================================================
module superscalar_top (
    input wire clk,
    input wire rst
);

    // -----------------------------------------------------------------------
    // Signal Declarations
    // -----------------------------------------------------------------------
    // PC_MUX
    wire [15:0] pc_imm2;
    wire [1:0]  pc_src;
    wire [15:0] pc;
    wire [15:0] alu1_out;
    wire [15:0] alu1_b;
    wire [15:0] bp_pc;
    // PC
    wire        pc_en;
    wire        stall1;
    wire        stall2;
    wire [15:0] pc_in;
    wire [15:0] pc_out_ex;
    wire [15:0] pc_out;
    wire [15:0] pc_incr;
    wire [15:0] pc_plus2_sig;  // renamed: avoids clash with component name
    wire        mispredicted_nt;
    // imem
    wire [15:0] instr1;
    wire [15:0] instr2;
    // PR1 (declared but driven directly in port map as per original)
    wire [15:0] pc1_f;
    wire [15:0] I1_f;
    wire [15:0] I2_f;
    wire [15:0] pc2_f;
    wire [15:0] pc1_d;
    wire [15:0] I1_d;
    wire [15:0] I2_d;
    wire [15:0] pc2_d;
    wire [15:0] pc1_temp;
    wire [15:0] pc2_temp;
    // Controller
    wire [2:0]  A1_1;
    wire [2:0]  A2_1;
    wire [2:0]  A3_1;
    wire [15:0] imm_1;
    wire [1:0]  pc_src_1;
    wire        pc_en_1;
    wire        stall_1;
    wire [4:0]  alu_control_1;
    wire [2:0]  A1_2;
    wire [2:0]  A2_2;
    wire [2:0]  A3_2;
    wire [15:0] imm_2;
    wire [1:0]  pc_src_2;
    wire        pc_en_2;
    wire        stall_2;
    wire [4:0]  alu_control_2;
    // PR2
    wire [15:0] pc1_dp;
    wire [15:0] pc2_dp;
    wire [2:0]  A1_1_dp;
    wire [2:0]  A2_1_dp;
    wire [2:0]  A3_1_dp;
    wire [15:0] imm_1_dp;
    wire [1:0]  pc_src_1_dp;
    wire        pc_en_1_dp;
    wire [4:0]  alu_control_1_dp;
    wire [2:0]  A1_2_dp;
    wire [2:0]  A2_2_dp;
    wire [2:0]  A3_2_dp;
    wire [15:0] imm_2_dp;
    wire [1:0]  pc_src_2_dp;
    wire        pc_en_2_dp;
    wire [4:0]  alu_control_2_dp;
    // DISPATCH: FROM ROB
    wire [2:0]  AR_dest_1;
    wire [2:0]  AR_dest_2;
    wire [15:0] RR_1;
    wire [15:0] RR_2;
    wire        commit_1;
    wire        commit_2;
    // FROM EXEC (Integer CDB)
    wire [15:0] alu_out_1;
    wire [15:0] alu_out_2;
    wire [3:0]  instr_tag_1;
    wire [3:0]  instr_tag_2;
    wire        data_valid_1;
    wire        data_valid_2;
    // FROM EXEC (Flag CDB)
    wire [7:0]  cfb_flag1;
    wire [7:0]  cfb_flag2;
    wire [7:0]  cfb_flag3;
    wire [3:0]  cfb_tag1;
    wire [3:0]  cfb_tag2;
    wire [3:0]  cfb_tag3;
    wire        cfb_valid1;
    wire        cfb_valid2;
    wire        cfb_valid3;
    // TO ROB
    wire        busy1_rob;
    wire        busy2_rob;
    wire [15:0] pc1_rob;
    wire [15:0] pc2_rob;
    wire [2:0]  rd1_rob;
    wire [2:0]  rd2_rob;
    wire [3:0]  rd1_tag_rob;
    wire [3:0]  rd2_tag_rob;
    wire [3:0]  waddr1_rob_disp;
    wire [3:0]  waddr2_rob_disp;
    wire [7:0]  flag_data1_rob;
    wire [7:0]  flag_data2_rob;
    wire [3:0]  flag_tag1_rob;
    wire [3:0]  flag_tag2_rob;
    // TO FETCH
    wire        allow_fetch;
    // TO EXEC
    wire [97:0] issue_data1;
    wire [97:0] issue_data2;
    wire        issue_valid1;
    wire        issue_valid2;
    // Scheduler Flags
    wire [7:0]  flag_in_1;
    wire [7:0]  flag_in_2;
    // ALU1
    wire [15:0] alu1_a;
    wire [15:0] imm1;
    wire [7:0]  flag1_in;
    wire [4:0]  alu_opcode1;
    wire [3:0]  instr_tag1_alu;
    wire [15:0] pc_instr;
    wire        branch_ex;
    // ALU1 Outputs
    wire [7:0]  flag1_out;
    wire        branch;
    wire [2:0]  branch_tag;
    wire [3:0]  tag1_out;
    wire [15:0] pc_branch;
    // ALU2
    wire [15:0] alu2_a;
    wire [15:0] alu2_b;
    wire [15:0] imm2;
    wire [7:0]  flag2_in;
    wire [4:0]  alu_opcode2;
    wire [3:0]  instr_tag2_alu;
    // ALU2 Outputs
    wire [15:0] alu2_out;
    wire [7:0]  flag2_out;
    wire [3:0]  tag2_out;
    // ALU3
    wire [15:0] alu3_a;
    wire [15:0] alu3_b;
    wire [15:0] imm3;
    wire [7:0]  flag3_in;
    wire [4:0]  alu_opcode3;
    wire [3:0]  instr_tag3_alu;
    // ALU3 Outputs
    wire [15:0] alu3_out;
    wire [7:0]  flag3_out;
    wire [3:0]  tag3_out;
    wire        store_sig;           // renamed: avoids reserved word conflict
    wire [15:0] store_data_alu;
    wire        store_valid;
    // Store Buffer: FROM ROB
    wire        store_valid_1;
    wire        store_valid_2;
    wire [15:0] store_addr_out_1;
    wire [15:0] store_addr_out_2;
    wire [15:0] store_data_out_1;
    wire [15:0] store_data_out_2;
    // To Memory
    wire [15:0] store_addr;
    wire [15:0] store_data;
    wire        store_we;
    // BP
    wire [15:0] speculation_pc;
    wire        speculation;
    wire        mispredicted;
    wire [15:0] mispredicted_pc;
    // Data memory output (implicit wire in Verilog)
    wire [15:0] dmem_read_data;
    // Dependency signals from controller_super (implicit wires in Verilog)
    wire dep1;
    wire dep2;
    wire dep3;
    wire dep4;
    wire dep5;
    wire dep6;
    wire dep7;
    wire dep8;
    wire dep9;

wire stall_rob;
    // -----------------------------------------------------------------------
    // Concurrent Signal Assignments
    // (direct translation of Verilog assign statements)
    // -----------------------------------------------------------------------
    assign pc_en = pc_en_1 & pc_en_2 & allow_fetch & (~stall_rob);
    //assign pc_in = mispredicted_nt ? pc_branch : pc;

    // -----------------------------------------------------------------------
    // PC MUX instantiation
    // -----------------------------------------------------------------------
    mux41 pc_mux (
        .a   (bp_pc),
        //.a   (pc_incr),
        .b   (pc_imm2),
        .c   (alu1_out),
        .d   (alu1_b),
        .sel (pc_src),
        .y   (pc_in)
    );

    // -----------------------------------------------------------------------
    // PC instantiation
    // -----------------------------------------------------------------------
    PC_reg pc_main (
        .clk    (clk),
        .rst    (rst),
        .pc_en  (pc_en),
        .stall1 (stall1),
        .stall2 (stall2),
        .flush1 (1'b0),    // connected to 1'b0 in Verilog
        .flush2 (1'b0),    // connected to 1'b0 in Verilog
        .pc_in  (pc_in),
        .pc_out (pc_out),
        .pc_incr(pc_incr)
    );

    // -----------------------------------------------------------------------
    // pc_plus2 instantiation
    // -----------------------------------------------------------------------
    pc_plus2 u_pc_plus2 (
        .pc_in  (pc_out),
        .pc_out (pc_plus2_sig)
    );

    // -----------------------------------------------------------------------
    // Instruction Memory instantiation
    // -----------------------------------------------------------------------
    instruction_memory imem (
        .pc         (pc_out),
        .instr1_out (instr1),
        .instr2_out (instr2)
    );

    // -----------------------------------------------------------------------
    // Pipeline Register 1 instantiation
    // Note: .flush() left unconnected in Verilog; tied to 1'b0 here
    // -----------------------------------------------------------------------
    pipeline_reg1 PR1 (
        .clk    (clk),
        .reset  (rst),
        .pc1_f  (pc_out),
        .I1_f   (instr1),
        .I2_f   (instr2),
        .pc2_f  (pc_plus2_sig),
        .stall1 (stall1),
        .stall2 (stall2),
        .flush  (1'b0),   // .flush() unconnected in Verilog
        .pc1_d  (pc1_d),
        .I1_d   (I1_d),
        .I2_d   (I2_d),
        .pc2_d  (pc2_d)
    );

    // -----------------------------------------------------------------------
    // Controller instantiation
    // Note: open outputs correspond to unconnected () ports in Verilog
    // -----------------------------------------------------------------------
    controller_super Controller (
        .clk           (clk),
        .rst           (rst),
        .instr1        (I1_d),
        .instr2        (I2_d),
        .pc1_in         (pc1_d),
        .pc2_in         (pc2_d),
        // Slot-1
        .A1_1          (A1_1),
        .A2_1          (A2_1),
        .A3_1          (A3_1),
        .imm_1         (imm_1),
        .pc_src_1      (pc_src_1),
        .pc_en_1       (pc_en_1),
        .stall_1       (stall1),
        .alu_control_1 (alu_control_1),
        .mem_write_1   (),   // .mem_write_1() in Verilog
        .flag_lw_1     (),   // .flag_lw_1() in Verilog
        .flag_sw_1     (),   // .flag_sw_1() in Verilog
        // Slot-2
        .A1_2          (A1_2),
        .A2_2          (A2_2),
        .A3_2          (A3_2),
        .imm_2         (imm_2),
        .pc_src_2      (pc_src_2),
        .pc_en_2       (pc_en_2),
        .stall_2       (stall2),
        .alu_control_2 (alu_control_2),
        .mem_write_2   (),   // .mem_write_2() in Verilog
        .flag_lw_2     (),   // .flag_lw_2() in Verilog
        .flag_sw_2     (),   // .flag_sw_2() in Verilog
        .dep1          (dep1),
        .dep2          (dep2),
        .dep3          (dep3),
        .dep4          (dep4),
        .dep5          (dep5),
        .dep6          (dep6),
        .dep7          (dep7),
        .dep8          (dep8),
        .dep9          (dep9),
        .pc1_out        (pc1_temp),
        .pc2_out        (pc2_temp)
    );

    // -----------------------------------------------------------------------
    // Pipeline Register 2 instantiation
    // -----------------------------------------------------------------------
    pipeline_reg2 PR2 (
        .clk              (clk),
        .reset            (rst),
        .pc1_d            (pc1_temp),
        .pc2_d            (pc2_temp),
        .A1_1_d           (A1_1),
        .A2_1_d           (A2_1),
        .A3_1_d           (A3_1),
        .imm_1_d          (imm_1),
        .pc_src_1_d       (pc_src_1),
        .pc_en_1_d        (pc_en_1),
        .alu_control_1_d  (alu_control_1),
        .mem_write_1_d    (1'b0),    // 1'b0 in Verilog
        .A1_2_d           (A1_2),
        .A2_2_d           (A2_2),
        .A3_2_d           (A3_2),
        .imm_2_d          (imm_2),
        .pc_src_2_d       (pc_src_2),
        .pc_en_2_d        (pc_en_2),
        .alu_control_2_d  (alu_control_2),
        .mem_write_2_d    (1'b0),    // 1'b0 in Verilog
        .flush            (1'b0),    // 1'b0 in Verilog
        .pc1_dp           (pc1_dp),
        .pc2_dp           (pc2_dp),
        .A1_1_dp          (A1_1_dp),
        .A2_1_dp          (A2_1_dp),
        .A3_1_dp          (A3_1_dp),
        .imm_1_dp         (imm_1_dp),
        .pc_src_1_dp      (pc_src_1_dp),
        .pc_en_1_dp       (pc_en_1_dp),
        .alu_control_1_dp (alu_control_1_dp),
        .mem_write_1_dp   (),   // .mem_write_1_dp() in Verilog
        .A1_2_dp          (A1_2_dp),
        .A2_2_dp          (A2_2_dp),
        .A3_2_dp          (A3_2_dp),
        .imm_2_dp         (imm_2_dp),
        .pc_src_2_dp      (pc_src_2_dp),
        .pc_en_2_dp       (pc_en_2_dp),
        .alu_control_2_dp (alu_control_2_dp),
        .mem_write_2_dp   ()    // .mem_write_2_dp() in Verilog
    );

    // -----------------------------------------------------------------------
    // Dispatch instantiation
    // -----------------------------------------------------------------------
    dispatch_top dispatch (
        .clk              (clk),
        .reset            (rst),
        // FROM PR2
        .rs1_1            (A1_1_dp),
        .rs2_1            (A2_1_dp),
        .rd_1             (A3_1_dp),
        .imm1             (imm_1_dp),
        .alu1             (alu_control_1_dp),
        .pc1              (pc1_dp),
        .rs1_2            (A1_2_dp),
        .rs2_2            (A2_2_dp),
        .rd_2             (A3_2_dp),
        .imm2             (imm_2_dp),
        .alu2             (alu_control_2_dp),
        .pc2              (pc2_dp),
        // FROM ROB
        .AR_dest_1        (AR_dest_1),
        .AR_dest_2        (AR_dest_2),
        .RR_1             (RR_1),
        .RR_2             (RR_2),
        .commit_1         (commit_1),
        .commit_2         (commit_2),
        // FROM EXEC
        .alu_out_1        (alu_out_1),
        .alu_out_2        (alu_out_2),
        .instr_tag_1      (instr_tag_1),
        .instr_tag_2      (instr_tag_2),
        .data_valid_1     (data_valid_1),
        .data_valid_2     (data_valid_2),
        // FLAG CDB 
        
        .cfb_flag1        (cfb_flag1),
        .cfb_flag2        (cfb_flag2),
        .cfb_flag3        (cfb_flag3),
        .cfb_tag1         (cfb_tag1),
        .cfb_tag2         (cfb_tag2),
        .cfb_tag3         (cfb_tag3),
        .cfb_valid1       (cfb_valid1),
        .cfb_valid2       (cfb_valid2),
        .cfb_valid3       (cfb_valid3), 
        // TO ROB
        .busy1_rob        (busy1_rob),
        .busy2_rob        (busy2_rob),
        .pc1_rob          (pc1_rob),
        .pc2_rob          (pc2_rob),
        .rd1_rob          (rd1_rob),
        .rd2_rob          (rd2_rob),
        .rd1_tag_rob      (rd1_tag_rob),
        .rd2_tag_rob      (rd2_tag_rob),
        .waddr1_rob_disp  (waddr1_rob_disp),
        .waddr2_rob_disp  (waddr2_rob_disp),
        .flag1_rob   (flag_data1_rob),
        .flag2_rob   (flag_data2_rob),
        .flag1_tag_rob    (flag_tag1_rob),
        .flag2_tag_rob    (flag_tag2_rob),
        // TO FETCH
        .allow_fetch      (allow_fetch),
        // TO EXEC
        .issue_data1      (issue_data1),
        .issue_data2      (issue_data2),
        .issue_valid1     (issue_valid1),
        .issue_valid2     (issue_valid2)
    );

    // -----------------------------------------------------------------------
    // Scheduler instantiation
    // -----------------------------------------------------------------------
    scheduler scheduler_inst (
        // Instruction 1
        .instr_valid_1  (issue_valid1),
        .opcode_1       (issue_data1[95:91]),
        .oprA_1         (issue_data1[90:75]),
        .oprB_1         (issue_data1[74:59]),
        .dest_1         (issue_data1[48:45]),
        .imm_1          (issue_data1[44:29]),
        .pc_1           (issue_data1[28:13]),
        .flag_in_1      (flag_in_1),
        // Instruction 2
        .instr_valid_2  (issue_valid2),
        .opcode_2       (issue_data2[95:91]),
        .oprA_2         (issue_data2[90:75]),
        .oprB_2         (issue_data2[74:59]),
        .dest_2         (issue_data2[48:45]),
        .imm_2          (issue_data2[44:29]),
        .pc_2           (issue_data2[28:13]),
        .flag_in_2      (flag_in_2),
        // ALU1
        .alu1_a         (alu1_a),
        .alu1_b         (alu1_b),
        .imm1           (imm1),
        .flag1_in       (flag1_in),
        .alu_control_1  (alu_opcode1),
        .instr_tag_1    (instr_tag1_alu),
        .pc_instr       (pc_instr),
        .branch_ex      (branch_ex),
        // ALU2
        .alu2_a         (alu2_a),
        .alu2_b         (alu2_b),
        .imm2           (imm2),
        .flag2_in       (flag2_in),
        .alu_control_2  (alu_opcode2),
        .instr_tag_2    (instr_tag2_alu),
        // ALU3
        .alu3_a         (alu3_a),
        .alu3_b         (alu3_b),
        .imm3           (imm3),
        .flag3_in       (flag3_in),
        .alu_control_3  (alu_opcode3),
        .instr_tag_3    (instr_tag3_alu),
        // Control
        .stall_out      ()   // .stall_out() in Verilog
    );

    // -----------------------------------------------------------------------
    // ALU1 instantiation
    // -----------------------------------------------------------------------
    alu1 ALU_1 (
        .a           (alu1_a),
        .b           (alu1_b),
        .imm1        (imm1),
        .alu_control (alu_opcode1),
        .flag1_in    (flag1_in),
        .tag1        (instr_tag1_alu),
        .pc_in       (pc_instr),
        .alu1_out    (alu1_out),
        .flag1_out   (flag1_out),
        .branch      (branch),
        .branch_tag  (branch_tag),
        .tag1_out    (tag1_out),
        .pc_out      (pc_branch),
        .pc_imm2     (pc_imm2),
        .pc_src      (pc_src)
    );

    // -----------------------------------------------------------------------
    // ALU2 instantiation
    // -----------------------------------------------------------------------
    alu2 ALU_2 (
        .a           (alu2_a),
        .b           (alu2_b),
        .imm2        (imm2),
        .alu_control (alu_opcode2),
        .flag2_in    (flag2_in),
        .tag2        (instr_tag2_alu),
        .alu2_out    (alu2_out),
        .flag2_out   (flag2_out),
        .tag2_out    (tag2_out)
    );

    // -----------------------------------------------------------------------
    // ALU3 instantiation
    // -----------------------------------------------------------------------
    alu3 ALU_3 (
        .a           (alu3_a),
        .b           (alu3_b),
        .imm         (imm3),
        .alu_control (alu_opcode3),
        .tag3        (instr_tag3_alu),
        .alu3_out    (alu3_out),
        .flag3_out   (flag3_out),
        .tag3_out    (tag3_out),
        .store       (store_sig),
        .store_data  (store_data_alu),
        .valid       (store_valid)
    );

    // -----------------------------------------------------------------------
    // CDB1 instantiation
    // Note: data_valid_1_in tied to 1'b1 (1'b1 in Verilog)
    // -----------------------------------------------------------------------
    cdb1 cdb1_inst (
        .clk              (clk),
        .rst              (rst),
        .alu1_result      (alu1_out),
        .tag1_in          (tag1_out),
        .data_valid_1_in  (1'b1),    // Assuming valid every cycle
        .alu_out_1        (alu_out_1),
        .instr_tag_1      (instr_tag_1),
        .data_valid_1     (data_valid_1)
    );

    // -----------------------------------------------------------------------
    // CDB2 instantiation
    // Note: data_valid_2_in tied to 1'b1 (1'b1 in Verilog)
    // -----------------------------------------------------------------------
    cdb2 cdb2_inst (
        .clk              (clk),
        .rst              (rst),
        .alu2_result      (alu2_out),
        .tag2_in          (tag2_out),
        .data_valid_2_in  (1'b1),
        .alu_out_2        (alu_out_2),
        .instr_tag_2      (instr_tag_2),
        .data_valid_2     (data_valid_2)
    );

    // -----------------------------------------------------------------------
    // CFB instantiation
    // Note: all valid_in ports tied to 1'b1 (1'b1 in Verilog)
    // -----------------------------------------------------------------------
    cfb cfb_inst (
        .clk        (clk),
        .rst        (rst),
        .flag1_in   (flag1_out),
        .tag1_in    (tag1_out),
        .valid1_in  (1'b1),
        .flag2_in   (flag2_out),
        .tag2_in    (tag2_out),
        .valid2_in  (1'b1),
        .flag3_in   (flag3_out),
        .tag3_in    (tag3_out),
        .valid3_in  (1'b1),
        .cfb_flag1  (cfb_flag1),
        .cfb_tag1   (cfb_tag1),
        .cfb_valid1 (cfb_valid1),
        .cfb_flag2  (cfb_flag2),
        .cfb_tag2   (cfb_tag2),
        .cfb_valid2 (cfb_valid2),
        .cfb_flag3  (cfb_flag3),
        .cfb_tag3   (cfb_tag3),
        .cfb_valid3 (cfb_valid3)
    );

    // -----------------------------------------------------------------------
    // Store Buffer instantiation
    // -----------------------------------------------------------------------
    store_buffer store_buffer_inst (
        .clk              (clk),
        .rst              (rst),
        .store_valid_1    (store_valid_1),
        .store_addr_in_1  (store_addr_out_1),
        .store_data_in_1  (store_data_out_1),
        .store_valid_2    (store_valid_2),
        .store_addr_in_2  (store_addr_out_2),
        .store_data_in_2  (store_data_out_2),
        .store_addr_out   (store_addr),
        .store_data_out   (store_data),
        .store_we         (store_we),
        .full             (),   // .full() in Verilog
        .empty            ()    // .empty() in Verilog
    );

    // -----------------------------------------------------------------------
    // Data Memory instantiation
    // -----------------------------------------------------------------------
    data_memory dmem (
        .clk            (clk),
        .rst            (rst),
        .store_addr     (store_addr),
        .alu3_out       (alu3_out),
        .store          (store_sig),
        .store_we       (store_we),
        .store_data     (store_data),
        .dmem_read_data (dmem_read_data)
    );

    // -----------------------------------------------------------------------
    // ROB instantiation
    // -----------------------------------------------------------------------
    rob u_rob (
        .clk              (clk),
        .rst              (rst),
        // Dispatch
        .busy1_rob        (busy1_rob),
        .pc1_rob          (pc1_rob),
        .rd1_rob          (rd1_rob),
        .rd1_tag_rob      (rd1_tag_rob),
        .flag1_rob        (8'b0),   // 8'b0 in Verilog
        .flag1_tag_rob    (4'b0),   // 4'b0 in Verilog
        .waddr1_rob_disp  (waddr1_rob_disp),
        .busy2_rob        (busy2_rob),
        .pc2_rob          (pc2_rob),
        .rd2_rob          (rd2_rob),
        .rd2_tag_rob      (rd2_tag_rob),
        .flag2_rob        (8'b0),   // 8'b0 in Verilog
        .flag2_tag_rob    (4'b0),   // 4'b0 in Verilog
        .waddr2_rob_disp  (waddr2_rob_disp),
        // Speculation
        .speculation      (speculation),
        .speculation_pc   (speculation_pc),
        // CDB1
        .alu_out_1        (alu_out_1),
        .instr_tag_1      (instr_tag_1),
        .data_valid_1     (data_valid_1),
        .branch1_in       (branch),
        .branch_tag1_in   (branch_tag),
        .pc_branch_in     (pc_branch),
        // CDB2
        .alu_out_2        (alu_out_2),
        .instr_tag_2      (instr_tag_2),
        .data_valid_2     (data_valid_2),
        // CFB
        .cfb_flag1        (cfb_flag1),
        .cfb_tag1         (cfb_tag1),
        .cfb_valid1       (cfb_valid1),
        .cfb_flag2        (cfb_flag2),
        .cfb_tag2         (cfb_tag2),
        .cfb_valid2       (cfb_valid2),
        .cfb_flag3        (cfb_flag3),
        .cfb_tag3         (cfb_tag3),
        .cfb_valid3       (cfb_valid3),
        // ALU3
        .alu3_out_in      (alu3_out),
        .store_in         (store_sig),
        .store_data_in    (store_data_alu),
        .tag3_in          (tag3_out),
        .alu3_valid       (store_valid),
        .dmem_read_data   (dmem_read_data),
        // Misprediction
        .misprediction    (mispredicted),
        .misprediction_pc (mispredicted_pc),
        // Commit
        .AR_dest_1        (AR_dest_1),
        .wb_data_1        (RR_1),
        .commit_1         (commit_1),
        .AR_dest_2        (AR_dest_2),
        .wb_data_2        (RR_2),
        .commit_2         (commit_2),
        // Flag commit
        .flag_out_1       (),   // .flag_out_1() in Verilog
        .flag_tag_out_1   (),   // .flag_tag_out_1() in Verilog
        .flag_commit_1    (),   // .flag_commit_1() in Verilog
        .flag_out_2       (),   // .flag_out_2() in Verilog
        .flag_tag_out_2   (),   // .flag_tag_out_2() in Verilog
        .flag_commit_2    (),   // .flag_commit_2() in Verilog
        // Store Buffer
        .store_addr_out_1 (store_addr_out_1),
        .store_data_out_1 (store_data_out_1),
        .store_valid_1    (store_valid_1),
        .store_addr_out_2 (store_addr_out_2),
        .store_data_out_2 (store_data_out_2),
        .store_valid_2    (store_valid_2),
        // Flush
        .flush_out        (),   // .flush_out() in Verilog
        .flush_tail_out   (),    // .flush_tail_out() in Verilog
        .stall ( stall_rob)
    );

    // -----------------------------------------------------------------------
    // Branch Predictor instantiation
    // -----------------------------------------------------------------------
    branch_predictor bp (
        .clk             (clk),
        .rst             (rst),
        .pc              (pc_out),
        .incr_pc         (pc_incr),
        .branch_ex       (branch_ex),
        .branch          (branch),
        .pc_out          (pc_branch),
        .pc_imm2         (pc_imm2),
        .alu1_b          (alu1_b),
        .bp_pc           (bp_pc),
        .speculation_pc  (speculation_pc),
        .speculation     (speculation),
        .mispredicted    (mispredicted),
        .mispredicted_nt (mispredicted_nt),
        .mispredicted_pc (mispredicted_pc)
    );

endmodule

// ===========================================================================
// Entity: mux41  (4x1 Multiplexer)
// Direct conversion of the Verilog module at the bottom of the source file
// ===========================================================================
module mux41 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire [15:0] c,
    input  wire [15:0] d,
    input  wire [1:0]  sel,
    output reg  [15:0] y
);

    always @(a, b, c, d, sel) begin
        case (sel)
            2'b00:   y = a;
            2'b01:   y = b;
            2'b10:   y = c;
            2'b11:   y = d;
            default: y = 16'b0;
        endcase
    end

endmodule
