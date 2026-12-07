module alu1 (
    input  [15:0] a,
    input  [15:0] b,
    input  [15:0] imm1,
    input  [4:0]  alu_control,
    input  [7:0]  flag1_in,
    input  [3:0]  tag1,
    input  [15:0] pc_in,
    output [15:0] alu1_out,
    output [7:0]  flag1_out,
    output        branch,
    output [2:0]  branch_tag,
    output [3:0]  tag1_out,
    output [15:0] pc_out,
    output [15:0] pc_imm2,
    output [1:0]  pc_src
);

assign pc_imm2 = pc_in + imm1;
assign tag1_out = tag1;
assign pc_out   = pc_in;

reg [15:0] r_alu1_out;
reg [7:0]  r_flag1_out;
reg        r_branch;
reg [2:0]  r_branch_tag;
reg [1:0]  r_pc_src;

assign alu1_out    = r_alu1_out;
assign flag1_out   = r_flag1_out;
assign branch      = r_branch;
assign branch_tag  = r_branch_tag;
assign pc_src      = r_pc_src;

reg signed [15:0] t_a;
reg signed [15:0] t_b;
reg signed [15:0] t_alu_out;
reg               t_carry_out;
reg               t_zero_out;
reg signed [16:0] t_temp;
reg               carry_in;
reg               zero_in;
reg [16:0]        t_imm;
reg [2:0]         t_branch_tag;
reg [1:0]         t_pc_src;
reg               t_branch;

always @(*) begin
    t_a         = $signed(a);
    t_b         = $signed(b);
    t_imm       = {1'b0, imm1};
    carry_in    = flag1_in[1];
    zero_in     = flag1_in[0];

    t_zero_out   = zero_in;
    t_alu_out    = 16'h0;
    t_carry_out  = carry_in;
    t_branch     = 1'b0;
    t_branch_tag = 3'b0;
    t_pc_src     = 2'b00;

    case (alu_control)
        5'd0: begin
            t_temp      = {t_a[15], t_a} + {t_b[15], t_b};
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
            t_pc_src    = 2'b00;
        end
        5'd1: begin
            if (carry_in) begin
                t_temp      = {t_a[15], t_a} + {t_b[15], t_b};
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
                t_pc_src    = 2'b00;
            end
        end
        5'd2: begin
            if (zero_in) begin
                t_temp      = {t_a[15], t_a} + {t_b[15], t_b};
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
                t_pc_src    = 2'b00;
            end
        end
        5'd3: begin
            t_temp = {t_a[15], t_a} + {t_b[15], t_b};
            if (carry_in) t_temp = t_temp + 17'd1;
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
            t_pc_src    = 2'b00;
        end
        5'd4: begin
            t_temp      = {t_a[15], t_a} + {~t_b[15], ~t_b};
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
            t_pc_src    = 2'b00;
        end
        5'd5: begin
            if (carry_in) begin
                t_temp      = {t_a[15], t_a} + {~t_b[15], ~t_b};
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
                t_pc_src    = 2'b00;
            end
        end
        5'd6: begin
            if (zero_in) begin
                t_temp = {t_a[15], t_a} + {~t_b[15], ~t_b};
                if (carry_in) t_temp = t_temp + 17'd1;
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
                t_pc_src    = 2'b00;
            end
        end
        5'd7: begin
            t_temp = {t_a[15], t_a} + {~t_b[15], ~t_b};
            if (carry_in) t_temp = t_temp + 17'd1;
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
            t_pc_src    = 2'b00;
        end
        5'd8: begin
            t_temp      = {t_a[15], t_a} + $signed(t_imm);
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
            t_pc_src    = 2'b00;
        end
        5'd9: begin
            t_alu_out = ~(t_a & t_b);
            t_pc_src  = 2'b00;
        end
        5'd10: begin
            if (carry_in) begin
                t_alu_out = ~(t_a & t_b);
                t_pc_src  = 2'b00;
            end
        end
        5'd11: begin
            if (zero_in) begin
                t_alu_out = ~(t_a & t_b);
                t_pc_src  = 2'b00;
            end
        end
        5'd12: begin
            t_alu_out = ~(t_a & ~t_b);
            t_pc_src  = 2'b00;
        end
        5'd13: begin
            if (carry_in) begin
                t_alu_out = ~(t_a & ~t_b);
                t_pc_src  = 2'b00;
            end
        end
        5'd14: begin
            if (zero_in) begin
                t_alu_out = ~(t_a & ~t_b);
                t_pc_src  = 2'b00;
            end
        end
        5'd15: begin
            t_alu_out = t_a + $signed(t_imm);
            t_pc_src  = 2'b00;
        end
        5'd22: begin
            t_branch     = (t_a == t_b) ? 1'b1 : 1'b0;
            t_branch_tag = t_branch_tag + 3'd1;
            t_pc_src     = 2'b01;
        end
        5'd23: begin
            t_branch     = (t_a < t_b) ? 1'b1 : 1'b0;
            t_branch_tag = t_branch_tag + 3'd1;
            t_pc_src     = 2'b01;
        end
        5'd24: begin
            t_branch     = ((t_a < t_b) || (t_a == t_b)) ? 1'b1 : 1'b0;
            t_branch_tag = t_branch_tag + 3'd1;
            t_pc_src     = 2'b01;
        end
        5'd25: begin
            t_branch     = 1'b1;
            t_branch_tag = t_branch_tag + 3'd1;
            t_pc_src     = 2'b01;
        end
        5'd26: begin
            t_alu_out    = t_a;
            t_branch     = 1'b1;
            t_branch_tag = t_branch_tag + 3'd1;
            t_pc_src     = 2'b10;
        end
        5'd27: begin
            t_alu_out    = t_a + $signed(t_imm);
            t_branch     = 1'b1;
            t_branch_tag = t_branch_tag + 3'd1;
            t_pc_src     = 2'b11;
        end
        default: begin
            t_alu_out   = 16'h0;
            t_carry_out = carry_in;
            t_zero_out  = zero_in;
            t_branch    = 1'b0;
            t_pc_src    = 2'b00;
        end
    endcase

    if (alu_control <= 5'd15) begin
        t_zero_out = (t_alu_out == 16'h0) ? 1'b1 : 1'b0;
    end else begin
        t_zero_out = 1'b0;
    end

    r_alu1_out   = t_alu_out;
    r_flag1_out  = {6'b0, t_carry_out, t_zero_out};
    r_branch     = t_branch;
    r_branch_tag = t_branch_tag;
    r_pc_src     = t_pc_src;
end

endmodule
