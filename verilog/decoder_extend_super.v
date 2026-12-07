module decoder_extend_super (
    input        clk,
    input        rst,
    input  [15:0] instr1,
    input  [15:0] instr2,
    input  [2:0]  A1_1_in,
    input  [2:0]  A2_1_in,
    input  [2:0]  A3_1_in,
    input  [15:0] imm_1_in,
    input  [1:0]  pc_src_1_in,
    input         pc_en_1_in,
    input         stall_1_in,
    input  [4:0]  alu_control_1_in,
    input         mem_write_1_in,
    input  [2:0]  A1_2_in,
    input  [2:0]  A2_2_in,
    input  [2:0]  A3_2_in,
    input  [15:0] imm_2_in,
    input  [1:0]  pc_src_2_in,
    input         pc_en_2_in,
    input         stall_2_in,
    input  [4:0]  alu_control_2_in,
    input         mem_write_2_in,
    input [15:0] pc1_in,pc2_in,
    output reg [2:0]  A1_1,
    output reg [2:0]  A2_1,
    output reg [2:0]  A3_1,
    output reg [15:0] imm_1,
    output reg [1:0]  pc_src_1,
    output reg        pc_en_1,
    output reg        stall_1,
    output reg [4:0]  alu_control_1,
    output reg        mem_write_1,
    output reg        flag_lw_1,
    output reg        flag_sw_1,
    output reg [2:0]  A1_2,
    output reg [2:0]  A2_2,
    output reg [2:0]  A3_2,
    output reg [15:0] imm_2,
    output reg [1:0]  pc_src_2,
    output reg        pc_en_2,
    output reg        stall_2,
    output reg [4:0]  alu_control_2,
    output reg        mem_write_2,
    output reg        flag_lw_2,
    output reg        flag_sw_2,
    output reg [15:0] pc1_out,pc2_out
);

reg [2:0]  i1;
reg [3:0]  j1;
reg        flag1;
reg [15:0] instr_temp1;

reg [2:0]  i2;
reg [3:0]  j2;
reg        flag2;
reg [15:0] instr_temp2;

always @(posedge clk) begin
    if (rst) begin
        A1_1 <= 3'b0; A2_1 <= 3'b0; A3_1 <= 3'b0;
        imm_1 <= 16'h0;
        pc_src_1 <= 2'b0; pc_en_1 <= 1'b0; stall_1 <= 1'b0;
        alu_control_1 <= 5'b11111; mem_write_1 <= 1'b0;
        flag_lw_1 <= 1'b0; flag_sw_1 <= 1'b0;
        i1 <= 3'b0; j1 <= 4'b0; flag1 <= 1'b0;
        instr_temp1 <= 16'h0;
        A1_2 <= 3'b0; A2_2 <= 3'b0; A3_2 <= 3'b0;
        imm_2 <= 16'h0;
        pc_src_2 <= 2'b0; pc_en_2 <= 1'b0; stall_2 <= 1'b0;
        alu_control_2 <= 5'b11111; mem_write_2 <= 1'b0;
        flag_lw_2 <= 1'b0; flag_sw_2 <= 1'b0;
        i2 <= 3'b0; j2 <= 4'b0; flag2 <= 1'b0;
        instr_temp2 <= 16'h0;
        pc1_out<=16'b0; pc2_out<=16'b0;
    end else begin
        pc1_out<=pc1_in; pc2_out<=pc2_in;
        if (alu_control_1_in == 5'b10010) begin
            if (instr1[i1] && (i1 < 3'd7 || i1 == 3'd7)) begin
                A1_1          <= instr1[11:9];
                A3_1          <= 3'd7 - i1;
                imm_1         <= instr_temp1;
                mem_write_1   <= 1'b0;
                alu_control_1 <= 5'b10010;
                if (i1 == 3'd7) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                    i1 <= 3'b0; instr_temp1 <= 16'h0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    i1 <= i1 + 3'd1;
                    instr_temp1 <= instr_temp1 + 16'd2;
                end
                flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
            end else if (!instr1[i1] && (i1 < 3'd7 || i1 == 3'd7)) begin
                alu_control_1 <= 5'b11111;
                if (i1 == 3'd7) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0; i1 <= 3'b0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    i1 <= i1 + 3'd1;
                end
                flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0; instr_temp1 <= instr_temp1;
            end else begin
                i1 <= 3'b0; pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                instr_temp1 <= 16'h0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
            end

        end else if (alu_control_1_in == 5'b10011) begin
            if (j1 == 4'd0 && !flag1) begin
                A1_1          <= instr1[11:9];
                A3_1          <= 4'd8 - j1;
                imm_1         <= instr_temp1;
                mem_write_1   <= 1'b0;
                alu_control_1 <= 5'b10011;
                pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                flag_lw_1 <= 1'b1;
                instr_temp1 <= instr_temp1 + 16'd2;
                flag1 <= 1'b1;
            end else if (instr1[j1] && j1 < 4'd9) begin
                A1_1          <= instr1[11:9];
                A3_1          <= 4'd8 - j1;
                imm_1         <= instr_temp1;
                mem_write_1   <= 1'b0;
                alu_control_1 <= 5'b10011;
                flag1 <= 1'b0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
                if (j1 == 4'd8) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                    j1 <= 4'b0; instr_temp1 <= 16'h0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    j1 <= j1 + 4'd1;
                    instr_temp1 <= instr_temp1 + 16'd2;
                    flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
                end
            end else if (!instr1[j1] && j1 < 4'd9) begin
                alu_control_1 <= 5'b11111;
                flag1 <= 1'b0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
                if (j1 == 4'd8) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0; j1 <= 4'b0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    j1 <= j1 + 4'd1;
                end
                instr_temp1 <= instr_temp1;
            end else begin
                j1 <= 4'b0; flag1 <= 1'b0; pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                instr_temp1 <= 16'h0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
            end

        end else if (alu_control_1_in == 5'b10100) begin
            if (instr1[i1] && (i1 < 3'd7 || i1 == 3'd7)) begin
                A1_1          <= instr1[11:9];
                A2_1          <= 3'd7 - i1;
                imm_1         <= instr_temp1;
                mem_write_1   <= 1'b1;
                alu_control_1 <= 5'b10100;
                if (i1 == 3'd7) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                    i1 <= 3'b0; instr_temp1 <= 16'h0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    i1 <= i1 + 3'd1;
                    instr_temp1 <= instr_temp1 + 16'd2;
                end
                flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
            end else if (!instr1[i1] && (i1 < 3'd7 || i1 == 3'd7)) begin
                mem_write_1 <= 1'b0; alu_control_1 <= 5'b11111;
                if (i1 == 3'd7) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0; i1 <= 3'b0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    i1 <= i1 + 3'd1;
                end
                flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0; instr_temp1 <= instr_temp1;
            end else begin
                i1 <= 3'b0; pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                instr_temp1 <= 16'h0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
            end

        end else if (alu_control_1_in == 5'b10101) begin
            if (j1 == 4'd0 && !flag1) begin
                A1_1          <= instr1[11:9];
                A2_1          <= 4'd8 - j1;
                imm_1         <= instr_temp1;
                mem_write_1   <= 1'b1;
                alu_control_1 <= 5'b10101;
                pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                flag_sw_1 <= 1'b1;
                instr_temp1 <= instr_temp1 + 16'd2;
                flag1 <= 1'b1;
            end else if (instr1[j1] && j1 < 4'd9) begin
                A1_1          <= instr1[11:9];
                A2_1          <= 4'd8 - j1;
                imm_1         <= instr_temp1;
                mem_write_1   <= 1'b1;
                alu_control_1 <= 5'b10101;
                flag1 <= 1'b0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
                if (j1 == 4'd8) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                    j1 <= 4'b0; instr_temp1 <= 16'h0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    j1 <= j1 + 4'd1;
                    instr_temp1 <= instr_temp1 + 16'd2;
                end
            end else if (!instr1[j1] && j1 < 4'd9) begin
                mem_write_1 <= 1'b0; alu_control_1 <= 5'b11111;
                flag1 <= 1'b0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
                if (j1 == 4'd8) begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0; j1 <= 4'b0;
                end else begin
                    pc_src_1 <= 2'b00; pc_en_1 <= 1'b0; stall_1 <= 1'b1;
                    j1 <= j1 + 4'd1;
                end
                instr_temp1 <= instr_temp1;
            end else begin
                j1 <= 4'b0; pc_src_1 <= 2'b00; pc_en_1 <= 1'b1; stall_1 <= 1'b0;
                flag1 <= 1'b0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
                instr_temp1 <= 16'h0;
            end

        end else begin
            A1_1 <= A1_1_in; A2_1 <= A2_1_in; A3_1 <= A3_1_in;
            imm_1 <= imm_1_in; pc_src_1 <= pc_src_1_in;
            pc_en_1 <= pc_en_1_in; stall_1 <= stall_1_in;
            mem_write_1 <= mem_write_1_in; alu_control_1 <= alu_control_1_in;
            i1 <= 3'b0; j1 <= 4'b0; instr_temp1 <= 16'h0;
            flag1 <= 1'b0; flag_sw_1 <= 1'b0; flag_lw_1 <= 1'b0;
        end

        if (alu_control_1_in == 5'b10010 || alu_control_1_in == 5'b10011 ||
            alu_control_1_in == 5'b10100 || alu_control_1_in == 5'b10101) begin
            A1_2 <= 3'b0; A2_2 <= 3'b0; A3_2 <= 3'b0;
            imm_2 <= 16'h0; pc_src_2 <= 2'b0;
            pc_en_2 <= 1'b0; stall_2 <= 1'b1;
            alu_control_2 <= 5'b11111; mem_write_2 <= 1'b0;
            flag_lw_2 <= 1'b0; flag_sw_2 <= 1'b0;
            i2 <= 3'b0; j2 <= 4'b0; flag2 <= 1'b0; instr_temp2 <= 16'h0;

        end else if (alu_control_2_in == 5'b10010) begin
            A1_1 <= 3'b0; A2_1 <= 3'b0; A3_1 <= 3'b0;
            imm_1 <= 16'h0; pc_src_1 <= 2'b0;
            pc_en_1 <= 1'b0; stall_1 <= 1'b1;
            alu_control_1 <= 5'b11111; mem_write_1 <= 1'b0;
            flag_lw_1 <= 1'b0; flag_sw_1 <= 1'b0;
            i1 <= 3'b0; j1 <= 4'b0; flag1 <= 1'b0; instr_temp1 <= 16'h0;

            if (instr2[i2] && (i2 < 3'd7 || i2 == 3'd7)) begin
                A1_2          <= instr2[11:9];
                A3_2          <= 3'd7 - i2;
                imm_2         <= instr_temp2;
                mem_write_2   <= 1'b0;
                alu_control_2 <= 5'b10010;
                if (i2 == 3'd7) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                    i2 <= 3'b0; instr_temp2 <= 16'h0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    i2 <= i2 + 3'd1;
                    instr_temp2 <= instr_temp2 + 16'd2;
                end
                flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
            end else if (!instr2[i2] && (i2 < 3'd7 || i2 == 3'd7)) begin
                alu_control_2 <= 5'b11111;
                if (i2 == 3'd7) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0; i2 <= 3'b0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    i2 <= i2 + 3'd1;
                end
                flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0; instr_temp2 <= instr_temp2;
            end else begin
                i2 <= 3'b0; pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                instr_temp2 <= 16'h0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
            end

        end else if (alu_control_2_in == 5'b10011) begin
            A1_1 <= 3'b0; A2_1 <= 3'b0; A3_1 <= 3'b0;
            imm_1 <= 16'h0; pc_src_1 <= 2'b0;
            pc_en_1 <= 1'b0; stall_1 <= 1'b1;
            alu_control_1 <= 5'b11111; mem_write_1 <= 1'b0;
            flag_lw_1 <= 1'b0; flag_sw_1 <= 1'b0;
            i1 <= 3'b0; j1 <= 4'b0; flag1 <= 1'b0; instr_temp1 <= 16'h0;

            if (j2 == 4'd0 && !flag2) begin
                A1_2          <= instr2[11:9];
                A3_2          <= 4'd8 - j2;
                imm_2         <= instr_temp2;
                mem_write_2   <= 1'b0;
                alu_control_2 <= 5'b10011;
                pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                flag_lw_2 <= 1'b1;
                instr_temp2 <= instr_temp2 + 16'd2;
                flag2 <= 1'b1;
            end else if (instr2[j2] && j2 < 4'd9) begin
                A1_2          <= instr2[11:9];
                A3_2          <= 4'd8 - j2;
                imm_2         <= instr_temp2;
                mem_write_2   <= 1'b0;
                alu_control_2 <= 5'b10011;
                flag2 <= 1'b0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
                if (j2 == 4'd8) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                    j2 <= 4'b0; instr_temp2 <= 16'h0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    j2 <= j2 + 4'd1;
                    instr_temp2 <= instr_temp2 + 16'd2;
                    flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
                end
            end else if (!instr2[j2] && j2 < 4'd9) begin
                alu_control_2 <= 5'b11111;
                flag2 <= 1'b0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
                if (j2 == 4'd8) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0; j2 <= 4'b0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    j2 <= j2 + 4'd1;
                end
                instr_temp2 <= instr_temp2;
            end else begin
                j2 <= 4'b0; flag2 <= 1'b0; pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                instr_temp2 <= 16'h0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
            end

        end else if (alu_control_2_in == 5'b10100) begin
            A1_1 <= 3'b0; A2_1 <= 3'b0; A3_1 <= 3'b0;
            imm_1 <= 16'h0; pc_src_1 <= 2'b0;
            pc_en_1 <= 1'b0; stall_1 <= 1'b1;
            alu_control_1 <= 5'b11111; mem_write_1 <= 1'b0;
            flag_lw_1 <= 1'b0; flag_sw_1 <= 1'b0;
            i1 <= 3'b0; j1 <= 4'b0; flag1 <= 1'b0; instr_temp1 <= 16'h0;

            if (instr2[i2] && (i2 < 3'd7 || i2 == 3'd7)) begin
                A1_2          <= instr2[11:9];
                A2_2          <= 3'd7 - i2;
                imm_2         <= instr_temp2;
                mem_write_2   <= 1'b1;
                alu_control_2 <= 5'b10100;
                if (i2 == 3'd7) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                    i2 <= 3'b0; instr_temp2 <= 16'h0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    i2 <= i2 + 3'd1;
                    instr_temp2 <= instr_temp2 + 16'd2;
                end
                flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
            end else if (!instr2[i2] && (i2 < 3'd7 || i2 == 3'd7)) begin
                mem_write_2 <= 1'b0; alu_control_2 <= 5'b11111;
                if (i2 == 3'd7) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0; i2 <= 3'b0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    i2 <= i2 + 3'd1;
                end
                flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0; instr_temp2 <= instr_temp2;
            end else begin
                i2 <= 3'b0; pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                instr_temp2 <= 16'h0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
            end

        end else if (alu_control_2_in == 5'b10101) begin
            A1_1 <= 3'b0; A2_1 <= 3'b0; A3_1 <= 3'b0;
            imm_1 <= 16'h0; pc_src_1 <= 2'b0;
            pc_en_1 <= 1'b0; stall_1 <= 1'b1;
            alu_control_1 <= 5'b11111; mem_write_1 <= 1'b0;
            flag_lw_1 <= 1'b0; flag_sw_1 <= 1'b0;
            i1 <= 3'b0; j1 <= 4'b0; flag1 <= 1'b0; instr_temp1 <= 16'h0;

            if (j2 == 4'd0 && !flag2) begin
                A1_2          <= instr2[11:9];
                A2_2          <= 4'd8 - j2;
                imm_2         <= instr_temp2;
                mem_write_2   <= 1'b1;
                alu_control_2 <= 5'b10101;
                pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                flag_sw_2 <= 1'b1;
                instr_temp2 <= instr_temp2 + 16'd2;
                flag2 <= 1'b1;
            end else if (instr2[j2] && j2 < 4'd9) begin
                A1_2          <= instr2[11:9];
                A2_2          <= 4'd8 - j2;
                imm_2         <= instr_temp2;
                mem_write_2   <= 1'b1;
                alu_control_2 <= 5'b10101;
                flag2 <= 1'b0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
                if (j2 == 4'd8) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                    j2 <= 4'b0; instr_temp2 <= 16'h0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    j2 <= j2 + 4'd1;
                    instr_temp2 <= instr_temp2 + 16'd2;
                end
            end else if (!instr2[j2] && j2 < 4'd9) begin
                mem_write_2 <= 1'b0; alu_control_2 <= 5'b11111;
                flag2 <= 1'b0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
                if (j2 == 4'd8) begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0; j2 <= 4'b0;
                end else begin
                    pc_src_2 <= 2'b00; pc_en_2 <= 1'b0; stall_2 <= 1'b1;
                    j2 <= j2 + 4'd1;
                end
                instr_temp2 <= instr_temp2;
            end else begin
                j2 <= 4'b0; pc_src_2 <= 2'b00; pc_en_2 <= 1'b1; stall_2 <= 1'b0;
                flag2 <= 1'b0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
                instr_temp2 <= 16'h0;
            end

        end else begin
            A1_2 <= A1_2_in; A2_2 <= A2_2_in; A3_2 <= A3_2_in;
            imm_2 <= imm_2_in; pc_src_2 <= pc_src_2_in;
            pc_en_2 <= pc_en_2_in; stall_2 <= stall_2_in;
            mem_write_2 <= mem_write_2_in; alu_control_2 <= alu_control_2_in;
            i2 <= 3'b0; j2 <= 4'b0; instr_temp2 <= 16'h0;
            flag2 <= 1'b0; flag_sw_2 <= 1'b0; flag_lw_2 <= 1'b0;
        end

    end
end

endmodule
