module alu3 (
    input  [15:0] a,
    input  [15:0] b,
    input  [15:0] imm,
    input  [4:0]  alu_control,
    input  [3:0]  tag3,
    output [15:0] alu3_out,
    output [7:0]  flag3_out,
    output [3:0]  tag3_out,
    output        store,
    output [15:0] store_data,
    output        valid
);

reg [15:0] r_alu3_out;
reg [7:0]  r_flag3_out;
reg        r_store;
reg [15:0] r_store_data;
reg        r_valid;

assign alu3_out    = r_alu3_out;
assign flag3_out   = r_flag3_out;
assign tag3_out    = tag3;
assign store       = r_store;
assign store_data  = r_store_data;
assign valid       = r_valid;

reg [15:0] t_a;
reg [15:0] t_b;
reg [15:0] t_imm;
reg [15:0] t_addr;
reg        t_zero_out;
reg        t_store;
reg [15:0] t_store_data;
reg        t_valid;

always @(*) begin
    t_a   = a;
    t_b   = b;
    t_imm = imm;

    t_addr       = 16'h0;
    t_zero_out   = 1'b0;
    t_store      = 1'b0;
    t_store_data = 16'h0;
    t_valid      = 1'b0;

    case (alu_control)
        5'd16: begin
            t_addr  = t_a + t_imm;
            t_valid = 1'b1;
        end
        5'd17: begin
            t_addr       = t_a + t_imm;
            t_store      = 1'b1;
            t_store_data = t_b;
            t_valid      = 1'b1;
        end
        5'd18: begin
            t_addr  = t_a + t_imm;
            t_valid = 1'b1;
        end
        5'd20: begin
            t_addr       = t_a + t_imm;
            t_store      = 1'b1;
            t_store_data = t_b;
            t_valid      = 1'b1;
        end
        5'd19: begin
            t_addr  = t_a + t_imm;
            t_valid = 1'b1;
        end
        5'd21: begin
            t_addr       = t_a;
            t_store      = 1'b1;
            t_store_data = t_b;
            t_valid      = 1'b1;
        end
        default: begin
            t_addr  = 16'h0;
            t_valid = 1'b0;
        end
    endcase

    t_zero_out = (t_addr == 16'h0) ? 1'b1 : 1'b0;

    r_alu3_out    = t_addr;
    r_flag3_out   = {7'b0, t_zero_out};
    r_store       = t_store;
    r_store_data  = t_store_data;
    r_valid       = t_valid;
end

endmodule
