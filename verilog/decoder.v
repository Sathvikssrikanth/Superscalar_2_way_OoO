module decoder (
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
    output [2:0]  A1_2,
    output [2:0]  A2_2,
    output [2:0]  A3_2,
    output [15:0] imm_2,
    output [1:0]  pc_src_2,
    output        pc_en_2,
    output        stall_2,
    output [4:0]  alu_control_2,
    output        mem_write_2,
    output        dep1,
    output        dep2,
    output        dep3,
    output        dep4,
    output        dep5,
    output        dep6,
    output        dep7,
    output        dep8,
    output        dep9
);

reg [2:0]  s_A1_1;
reg [2:0]  s_A2_1;
reg [2:0]  s_A3_1;
reg [2:0]  s_A1_2;
reg [2:0]  s_A2_2;
reg [2:0]  s_A3_2;

assign A1_1 = s_A1_1;
assign A2_1 = s_A2_1;
assign A3_1 = s_A3_1;
assign A1_2 = s_A1_2;
assign A2_2 = s_A2_2;
assign A3_2 = s_A3_2;

assign dep1 = (s_A1_1 == s_A1_2) ? 1'b1 : 1'b0;
assign dep2 = (s_A1_1 == s_A2_2) ? 1'b1 : 1'b0;
assign dep3 = (s_A1_1 == s_A3_2) ? 1'b1 : 1'b0;
assign dep4 = (s_A2_1 == s_A1_2) ? 1'b1 : 1'b0;
assign dep5 = (s_A2_1 == s_A2_2) ? 1'b1 : 1'b0;
assign dep6 = (s_A2_1 == s_A3_2) ? 1'b1 : 1'b0;
assign dep7 = (s_A3_1 == s_A1_2) ? 1'b1 : 1'b0;
assign dep8 = (s_A3_1 == s_A2_2) ? 1'b1 : 1'b0;
assign dep9 = (s_A3_1 == s_A3_2) ? 1'b1 : 1'b0;

reg [15:0] r_imm_1;
reg [1:0]  r_pc_src_1;
reg        r_pc_en_1;
reg        r_stall_1;
reg [4:0]  r_alu_control_1;
reg        r_mem_write_1;

assign imm_1         = r_imm_1;
assign pc_src_1      = r_pc_src_1;
assign pc_en_1       = r_pc_en_1;
assign stall_1       = r_stall_1;
assign alu_control_1 = r_alu_control_1;
assign mem_write_1   = r_mem_write_1;

always @(*) begin
    s_A1_1        = 3'b0;
    s_A2_1        = 3'b0;
    s_A3_1        = 3'b0;
    r_imm_1         = 16'h0;
    r_pc_src_1      = 2'b00;
    r_pc_en_1       = 1'b0;
    r_stall_1       = 1'b0;
    r_mem_write_1   = 1'b0;
    r_alu_control_1 = 5'b11111;

    case (instr1[15:12])
        4'b0001: begin
            s_A1_1      = instr1[11:9];
            s_A2_1      = instr1[8:6];
            s_A3_1      = instr1[5:3];
            r_pc_src_1  = 2'b00;
            r_pc_en_1   = 1'b1;
            r_stall_1   = 1'b0;
            r_mem_write_1 = 1'b0;
            case (instr1[2:0])
                3'b000: r_alu_control_1 = 5'b00000;
                3'b010: r_alu_control_1 = 5'b00001;
                3'b001: r_alu_control_1 = 5'b00010;
                3'b011: r_alu_control_1 = 5'b00011;
                3'b100: r_alu_control_1 = 5'b00100;
                3'b110: r_alu_control_1 = 5'b00101;
                3'b101: r_alu_control_1 = 5'b00110;
                3'b111: r_alu_control_1 = 5'b00111;
                default: ;
            endcase
        end
        4'b0000: begin
            s_A1_1      = instr1[11:9];
            s_A3_1      = instr1[8:6];
            r_imm_1     = instr1[5] ? {10'b1111111111, instr1[5:0]} : {10'b0, instr1[5:0]};
            r_pc_src_1  = 2'b00;
            r_stall_1   = 1'b0;
            r_pc_en_1   = 1'b1;
            r_mem_write_1 = 1'b0;
            r_alu_control_1 = 5'b01000;
        end
        4'b0010: begin
            s_A1_1      = instr1[11:9];
            s_A2_1      = instr1[8:6];
            s_A3_1      = instr1[5:3];
            r_pc_src_1  = 2'b00;
            r_stall_1   = 1'b0;
            r_pc_en_1   = 1'b1;
            r_mem_write_1 = 1'b0;
            case (instr1[2:0])
                3'b000: r_alu_control_1 = 5'b01001;
                3'b010: r_alu_control_1 = 5'b01010;
                3'b001: r_alu_control_1 = 5'b01011;
                3'b100: r_alu_control_1 = 5'b01100;
                3'b110: r_alu_control_1 = 5'b01101;
                3'b101: r_alu_control_1 = 5'b01110;
                default: ;
            endcase
        end
        4'b0011: begin
            s_A3_1          = instr1[11:9];
            r_imm_1         = {7'b0, instr1[8:0]};
            r_pc_src_1      = 2'b00;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b01111;
        end
        4'b0100: begin
            s_A1_1      = instr1[8:6];
            s_A3_1      = instr1[11:9];
            r_imm_1     = instr1[5] ? {10'b1111111111, instr1[5:0]} : {10'b0, instr1[5:0]};
            r_pc_src_1  = 2'b00;
            r_stall_1   = 1'b0;
            r_pc_en_1   = 1'b1;
            r_mem_write_1 = 1'b0;
            r_alu_control_1 = 5'b10000;
        end
        4'b0101: begin
            s_A1_1      = instr1[8:6];
            s_A2_1      = instr1[11:9];
            r_imm_1     = instr1[5] ? {10'b1111111111, instr1[5:0]} : {10'b0, instr1[5:0]};
            r_pc_src_1  = 2'b00;
            r_stall_1   = 1'b0;
            r_pc_en_1   = 1'b1;
            r_mem_write_1 = 1'b1;
            r_alu_control_1 = 5'b10001;
        end
        4'b0110: begin
            s_A1_1      = instr1[8:6];
            s_A2_1      = instr1[11:9];
            r_imm_1     = {10'b0, instr1[5:0]};
            r_pc_src_1  = 2'b00;
            r_stall_1   = 1'b1;
            r_pc_en_1   = 1'b0;
            r_mem_write_1 = 1'b0;
            r_alu_control_1 = instr1[8] ? 5'b10011 : 5'b10010;
        end
        4'b0111: begin
            s_A1_1      = instr1[8:6];
            s_A2_1      = instr1[11:9];
            r_imm_1     = {10'b0, instr1[5:0]};
            r_pc_src_1  = 2'b00;
            r_stall_1   = 1'b1;
            r_pc_en_1   = 1'b1;
            r_mem_write_1 = 1'b1;
            r_alu_control_1 = instr1[8] ? 5'b10101 : 5'b10100;
        end
        4'b1000: begin
            s_A1_1          = instr1[11:9];
            s_A2_1          = instr1[8:6];
            r_imm_1         = {9'b0, instr1[5:0], 1'b0};
            r_pc_src_1      = 2'b01;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b10110;
        end
        4'b1001: begin
            s_A1_1          = instr1[11:9];
            s_A2_1          = instr1[8:6];
            r_imm_1         = {9'b0, instr1[5:0], 1'b0};
            r_pc_src_1      = 2'b01;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b10111;
        end
        4'b1010: begin
            s_A1_1          = instr1[11:9];
            s_A2_1          = instr1[8:6];
            r_imm_1         = {9'b0, instr1[5:0], 1'b0};
            r_pc_src_1      = 2'b01;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b11000;
        end
        4'b1100: begin
            s_A3_1          = instr1[11:9];
            r_imm_1         = {6'b0, instr1[8:0], 1'b0};
            r_pc_src_1      = 2'b01;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b11001;
        end
        4'b1101: begin
            s_A2_1          = instr1[8:6];
            s_A3_1          = instr1[11:9];
            r_pc_src_1      = 2'b11;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b11010;
        end
        4'b1111: begin
            s_A1_1          = instr1[11:9];
            r_imm_1         = {6'b0, instr1[8:0], 1'b0};
            r_pc_src_1      = 2'b10;
            r_pc_en_1       = 1'b1;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b11011;
        end
        default: begin
            s_A1_1          = 3'b0;
            s_A2_1          = 3'b0;
            s_A3_1          = 3'b0;
            r_imm_1         = 16'h0;
            r_pc_src_1      = 2'b00;
            r_pc_en_1       = 1'b0;
            r_stall_1       = 1'b0;
            r_mem_write_1   = 1'b0;
            r_alu_control_1 = 5'b11111;
        end
    endcase
end

reg [15:0] r_imm_2;
reg [1:0]  r_pc_src_2;
reg        r_pc_en_2;
reg        r_stall_2;
reg [4:0]  r_alu_control_2;
reg        r_mem_write_2;

assign imm_2         = r_imm_2;
assign pc_src_2      = r_pc_src_2;
assign pc_en_2       = r_pc_en_2;
assign stall_2       = r_stall_2;
assign alu_control_2 = r_alu_control_2;
assign mem_write_2   = r_mem_write_2;

always @(*) begin
    s_A1_2        = 3'b0;
    s_A2_2        = 3'b0;
    s_A3_2        = 3'b0;
    r_imm_2         = 16'h0;
    r_pc_src_2      = 2'b00;
    r_pc_en_2       = 1'b0;
    r_stall_2       = 1'b0;
    r_mem_write_2   = 1'b0;
    r_alu_control_2 = 5'b11111;

    case (instr2[15:12])
        4'b0001: begin
            s_A1_2      = instr2[11:9];
            s_A2_2      = instr2[8:6];
            s_A3_2      = instr2[5:3];
            r_pc_src_2  = 2'b00;
            r_pc_en_2   = 1'b1;
            r_stall_2   = 1'b0;
            r_mem_write_2 = 1'b0;
            case (instr2[2:0])
                3'b000: r_alu_control_2 = 5'b00000;
                3'b010: r_alu_control_2 = 5'b00001;
                3'b001: r_alu_control_2 = 5'b00010;
                3'b011: r_alu_control_2 = 5'b00011;
                3'b100: r_alu_control_2 = 5'b00100;
                3'b110: r_alu_control_2 = 5'b00101;
                3'b101: r_alu_control_2 = 5'b00110;
                3'b111: r_alu_control_2 = 5'b00111;
                default: ;
            endcase
        end
        4'b0000: begin
            s_A1_2      = instr2[11:9];
            s_A3_2      = instr2[8:6];
            r_imm_2     = instr2[5] ? {10'b1111111111, instr2[5:0]} : {10'b0, instr2[5:0]};
            r_pc_src_2  = 2'b00;
            r_stall_2   = 1'b0;
            r_pc_en_2   = 1'b1;
            r_mem_write_2 = 1'b0;
            r_alu_control_2 = 5'b01000;
        end
        4'b0010: begin
            s_A1_2      = instr2[11:9];
            s_A2_2      = instr2[8:6];
            s_A3_2      = instr2[5:3];
            r_pc_src_2  = 2'b00;
            r_stall_2   = 1'b0;
            r_pc_en_2   = 1'b1;
            r_mem_write_2 = 1'b0;
            case (instr2[2:0])
                3'b000: r_alu_control_2 = 5'b01001;
                3'b010: r_alu_control_2 = 5'b01010;
                3'b001: r_alu_control_2 = 5'b01011;
                3'b100: r_alu_control_2 = 5'b01100;
                3'b110: r_alu_control_2 = 5'b01101;
                3'b101: r_alu_control_2 = 5'b01110;
                default: ;
            endcase
        end
        4'b0011: begin
            s_A3_2          = instr2[11:9];
            r_imm_2         = {7'b0, instr2[8:0]};
            r_pc_src_2      = 2'b00;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b01111;
        end
        4'b0100: begin
            s_A1_2      = instr2[8:6];
            s_A3_2      = instr2[11:9];
            r_imm_2     = instr2[5] ? {10'b1111111111, instr2[5:0]} : {10'b0, instr2[5:0]};
            r_pc_src_2  = 2'b00;
            r_stall_2   = 1'b0;
            r_pc_en_2   = 1'b1;
            r_mem_write_2 = 1'b0;
            r_alu_control_2 = 5'b10000;
        end
        4'b0101: begin
            s_A1_2      = instr2[8:6];
            s_A2_2      = instr2[11:9];
            r_imm_2     = instr2[5] ? {10'b1111111111, instr2[5:0]} : {10'b0, instr2[5:0]};
            r_pc_src_2  = 2'b00;
            r_stall_2   = 1'b0;
            r_pc_en_2   = 1'b1;
            r_mem_write_2 = 1'b1;
            r_alu_control_2 = 5'b10001;
        end
        4'b0110: begin
            s_A1_2      = instr2[8:6];
            s_A2_2      = instr2[11:9];
            r_imm_2     = {10'b0, instr2[5:0]};
            r_pc_src_2  = 2'b00;
            r_stall_2   = 1'b1;
            r_pc_en_2   = 1'b0;
            r_mem_write_2 = 1'b0;
            r_alu_control_2 = instr2[8] ? 5'b10011 : 5'b10010;
        end
        4'b0111: begin
            s_A1_2      = instr2[8:6];
            s_A2_2      = instr2[11:9];
            r_imm_2     = {10'b0, instr2[5:0]};
            r_pc_src_2  = 2'b00;
            r_stall_2   = 1'b1;
            r_pc_en_2   = 1'b1;
            r_mem_write_2 = 1'b1;
            r_alu_control_2 = instr2[8] ? 5'b10101 : 5'b10100;
        end
        4'b1000: begin
            s_A1_2          = instr2[11:9];
            s_A2_2          = instr2[8:6];
            r_imm_2         = {9'b0, instr2[5:0], 1'b0};
            r_pc_src_2      = 2'b01;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b10110;
        end
        4'b1001: begin
            s_A1_2          = instr2[11:9];
            s_A2_2          = instr2[8:6];
            r_imm_2         = {9'b0, instr2[5:0], 1'b0};
            r_pc_src_2      = 2'b01;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b10111;
        end
        4'b1010: begin
            s_A1_2          = instr2[11:9];
            s_A2_2          = instr2[8:6];
            r_imm_2         = {9'b0, instr2[5:0], 1'b0};
            r_pc_src_2      = 2'b01;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b11000;
        end
        4'b1100: begin
            s_A3_2          = instr2[11:9];
            r_imm_2         = {6'b0, instr2[8:0], 1'b0};
            r_pc_src_2      = 2'b01;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b11001;
        end
        4'b1101: begin
            s_A2_2          = instr2[8:6];
            s_A3_2          = instr2[11:9];
            r_pc_src_2      = 2'b11;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b11010;
        end
        4'b1111: begin
            s_A1_2          = instr2[11:9];
            r_imm_2         = {6'b0, instr2[8:0], 1'b0};
            r_pc_src_2      = 2'b10;
            r_pc_en_2       = 1'b1;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b11011;
        end
        default: begin
            s_A1_2          = 3'b0;
            s_A2_2          = 3'b0;
            s_A3_2          = 3'b0;
            r_imm_2         = 16'h0;
            r_pc_src_2      = 2'b00;
            r_pc_en_2       = 1'b0;
            r_stall_2       = 1'b0;
            r_mem_write_2   = 1'b0;
            r_alu_control_2 = 5'b11111;
        end
    endcase
end

endmodule
