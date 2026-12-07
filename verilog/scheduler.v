module scheduler(
    input instr_valid_1,
    input [4:0] opcode_1,
    input [15:0] oprA_1,
    input [15:0] oprB_1,
    input [3:0] dest_1,
    input [15:0] imm_1,
    input [15:0] pc_1,
    input [7:0] flag_in_1,
    input instr_valid_2,
    input [4:0] opcode_2,
    input [15:0] oprA_2,
    input [15:0] oprB_2,
    input [3:0] dest_2,
    input [15:0] imm_2,
    input [15:0] pc_2,
    input [7:0] flag_in_2,
    output reg [15:0] alu1_a,
    output reg [15:0] alu1_b,
    output reg [15:0] imm1,
    output reg [7:0] flag1_in,
    output reg [4:0] alu_control_1,
    output reg [3:0] instr_tag_1,
    output reg [15:0] pc_instr,
    output reg branch_ex,
    output reg [15:0] alu2_a,
    output reg [15:0] alu2_b,
    output reg [15:0] imm2,
    output reg [7:0] flag2_in,
    output reg [4:0] alu_control_2,
    output reg [3:0] instr_tag_2,
    output reg [15:0] alu3_a,
    output reg [15:0] alu3_b,
    output reg [15:0] imm3,
    output reg [7:0] flag3_in,
    output reg [4:0] alu_control_3,
    output reg [3:0] instr_tag_3,
    output reg stall_out
);

    function is_ls;
        input [4:0] op;
        begin
            is_ls = (op >= 5'd16 && op <= 5'd21);
        end
    endfunction

    function is_branch;
        input [4:0] op;
        begin
            is_branch = (op >= 5'd22 && op <= 5'd27);
        end
    endfunction

    function is_al;
        input [4:0] op;
        begin
            is_al = (op <= 5'd15);
        end
    endfunction

    always @(*) begin
        alu1_a        = 16'b0;
        alu1_b        = 16'b0;
        imm1          = 16'b0;
        flag1_in      = 8'b0;
        alu_control_1 = 5'b0;
        instr_tag_1   = 4'b0;
        pc_instr      = 16'b0;
        branch_ex     = 1'b0;
        alu2_a        = 16'b0;
        alu2_b        = 16'b0;
        imm2          = 16'b0;
        flag2_in      = 8'b0;
        alu_control_2 = 5'b0;
        instr_tag_2   = 4'b0;
        alu3_a        = 16'b0;
        alu3_b        = 16'b0;
        imm3          = 16'b0;
        flag3_in      = 8'b0;
        alu_control_3 = 5'b0;
        instr_tag_3   = 4'b0;
        stall_out     = 1'b0;

        if (instr_valid_1 && instr_valid_2) begin
            if (is_al(opcode_1) && is_al(opcode_2)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1; branch_ex <= 1'b0;
                alu2_a <= oprA_2; alu2_b <= oprB_2; imm2 <= imm_2;
                flag2_in <= flag_in_2; alu_control_2 <= opcode_2;
                instr_tag_2 <= dest_2;
            end else if (is_al(opcode_1) && is_branch(opcode_2)) begin
                alu1_a <= oprA_2; alu1_b <= oprB_2; imm1 <= imm_2;
                flag1_in <= flag_in_2; alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; pc_instr <= pc_2;
                alu2_a <= oprA_1; alu2_b <= oprB_1; imm2 <= imm_1;
                flag2_in <= flag_in_1; alu_control_2 <= opcode_1;
                instr_tag_2 <= dest_1; branch_ex <= 1'b1;
            end else if (is_branch(opcode_1) && is_al(opcode_2)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1; branch_ex <= 1'b1;
                alu2_a <= oprA_2; alu2_b <= oprB_2; imm2 <= imm_2;
                flag2_in <= flag_in_2; alu_control_2 <= opcode_2;
                instr_tag_2 <= dest_2;
            end else if (is_branch(opcode_1) && is_branch(opcode_2)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1;
                stall_out <= 1'b1; branch_ex <= 1'b1;
            end else if (is_al(opcode_1) && is_ls(opcode_2)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1; branch_ex <= 1'b0;
                alu3_a <= oprA_2; alu3_b <= oprB_2; imm3 <= imm_2;
                flag3_in <= flag_in_2; alu_control_3 <= opcode_2;
                instr_tag_3 <= dest_2;
            end else if (is_ls(opcode_1) && is_al(opcode_2)) begin
                alu3_a <= oprA_1; alu3_b <= oprB_1; imm3 <= imm_1;
                flag3_in <= flag_in_1; alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1; branch_ex <= 1'b0;
                alu1_a <= oprA_2; alu1_b <= oprB_2; imm1 <= imm_2;
                flag1_in <= flag_in_2; alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; pc_instr <= pc_2;
            end else if (is_ls(opcode_1) && is_branch(opcode_2)) begin
                alu3_a <= oprA_1; alu3_b <= oprB_1; imm3 <= imm_1;
                flag3_in <= flag_in_1; alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1;
                alu1_a <= oprA_2; alu1_b <= oprB_2; imm1 <= imm_2;
                flag1_in <= flag_in_2; alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; pc_instr <= pc_2; branch_ex <= 1'b1;
            end else if (is_branch(opcode_1) && is_ls(opcode_2)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1; branch_ex <= 1'b1;
                alu3_a <= oprA_2; alu3_b <= oprB_2; imm3 <= imm_2;
                flag3_in <= flag_in_2; alu_control_3 <= opcode_2;
                instr_tag_3 <= dest_2;
            end else if (is_ls(opcode_1) && is_ls(opcode_2)) begin
                alu3_a <= oprA_1; alu3_b <= oprB_1; imm3 <= imm_1;
                flag3_in <= flag_in_1; alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1; stall_out <= 1'b1; branch_ex <= 1'b0;
            end
        end else if (instr_valid_1 && !instr_valid_2) begin
            if (is_al(opcode_1)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1; branch_ex <= 1'b0;
            end else if (is_branch(opcode_1)) begin
                alu1_a <= oprA_1; alu1_b <= oprB_1; imm1 <= imm_1;
                flag1_in <= flag_in_1; alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; pc_instr <= pc_1; branch_ex <= 1'b1;
            end else if (is_ls(opcode_1)) begin
                alu3_a <= oprA_1; alu3_b <= oprB_1; imm3 <= imm_1;
                flag3_in <= flag_in_1; alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1; branch_ex <= 1'b0;
            end
        end else if (!instr_valid_1 && instr_valid_2) begin
            if (is_al(opcode_2)) begin
                alu1_a <= oprA_2; alu1_b <= oprB_2; imm1 <= imm_2;
                flag1_in <= flag_in_2; alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; pc_instr <= pc_2; branch_ex <= 1'b0;
            end else if (is_branch(opcode_2)) begin
                alu1_a <= oprA_2; alu1_b <= oprB_2; imm1 <= imm_2;
                flag1_in <= flag_in_2; alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; pc_instr <= pc_2; branch_ex <= 1'b1;
            end else if (is_ls(opcode_2)) begin
                alu3_a <= oprA_2; alu3_b <= oprB_2; imm3 <= imm_2;
                flag3_in <= flag_in_2; alu_control_3 <= opcode_2;
                instr_tag_3 <= dest_2; branch_ex <= 1'b0;
            end
        end
    end

endmodule
