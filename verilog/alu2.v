module alu2 (
    input  [15:0] a,
    input  [15:0] b,
    input  [15:0] imm2,
    input  [4:0]  alu_control,
    input  [7:0]  flag2_in,
    input  [3:0]  tag2,
    output [15:0] alu2_out,
    output [7:0]  flag2_out,
    output [3:0]  tag2_out
);

assign tag2_out = tag2;

reg [15:0] r_alu2_out;
reg [7:0]  r_flag2_out;

assign alu2_out  = r_alu2_out;
assign flag2_out = r_flag2_out;

reg signed [15:0] t_a;
reg signed [15:0] t_b;
reg signed [15:0] t_alu_out;
reg               t_carry_out;
reg               t_zero_out;
reg signed [16:0] t_temp;
reg               carry_in;
reg               zero_in;
reg signed [16:0] t_imm;

always @(*) begin
    t_a         = $signed(a);
    t_b         = $signed(b);
    t_imm       = $signed({{1{imm2[15]}}, imm2});
    carry_in    = flag2_in[1];
    zero_in     = flag2_in[0];

    t_alu_out   = 16'h0;
    t_carry_out = carry_in;
    t_zero_out  = zero_in;

    case (alu_control)
        5'd0: begin
            t_temp      = {t_a[15], t_a} + {t_b[15], t_b};
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
        end
        5'd1: begin
            if (carry_in) begin
                t_temp      = {t_a[15], t_a} + {t_b[15], t_b};
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
            end
        end
        5'd2: begin
            if (zero_in) begin
                t_temp      = {t_a[15], t_a} + {t_b[15], t_b};
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
            end
        end
        5'd3: begin
            t_temp = {t_a[15], t_a} + {t_b[15], t_b};
            if (carry_in) t_temp = t_temp + 17'd1;
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
        end
        5'd4: begin
            t_temp      = {t_a[15], t_a} + {~t_b[15], ~t_b};
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
        end
        5'd5: begin
            if (carry_in) begin
                t_temp      = {t_a[15], t_a} + {~t_b[15], ~t_b};
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
            end
        end
        5'd6: begin
            if (zero_in) begin
                t_temp = {t_a[15], t_a} + {~t_b[15], ~t_b};
                if (carry_in) t_temp = t_temp + 17'd1;
                t_carry_out = t_temp[16];
                t_alu_out   = t_temp[15:0];
            end
        end
        5'd7: begin
            t_temp = {t_a[15], t_a} + {~t_b[15], ~t_b};
            if (carry_in) t_temp = t_temp + 17'd1;
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
        end
        5'd8: begin
            t_temp      = {t_a[15], t_a} + t_imm;
            t_carry_out = t_temp[16];
            t_alu_out   = t_temp[15:0];
        end
        5'd9:  t_alu_out = ~(t_a & t_b);
        5'd10: if (carry_in) t_alu_out = ~(t_a & t_b);
        5'd11: if (zero_in)  t_alu_out = ~(t_a & t_b);
        5'd12: t_alu_out = ~(t_a & ~t_b);
        5'd13: if (carry_in) t_alu_out = ~(t_a & ~t_b);
        5'd14: if (zero_in)  t_alu_out = ~(t_a & ~t_b);
        5'd15: t_alu_out = t_a + $signed(imm2);
        default: begin
            t_alu_out   = 16'h0;
            t_carry_out = carry_in;
            t_zero_out  = zero_in;
        end
    endcase

    if (alu_control <= 5'd15) begin
        t_zero_out = (t_alu_out == 16'h0) ? 1'b1 : 1'b0;
    end

    r_alu2_out  = t_alu_out;
    r_flag2_out = {6'b0, t_carry_out, t_zero_out};
end

endmodule
