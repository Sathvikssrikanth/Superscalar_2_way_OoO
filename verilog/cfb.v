module cfb (
    input        clk,
    input        rst,
    input  [7:0]  flag1_in,
    input  [3:0]  tag1_in,
    input         valid1_in,
    input  [7:0]  flag2_in,
    input  [3:0]  tag2_in,
    input         valid2_in,
    input  [7:0]  flag3_in,
    input  [3:0]  tag3_in,
    input         valid3_in,
    output reg [7:0]  cfb_flag1,
    output reg [3:0]  cfb_tag1,
    output reg        cfb_valid1,
    output reg [7:0]  cfb_flag2,
    output reg [3:0]  cfb_tag2,
    output reg        cfb_valid2,
    output reg [7:0]  cfb_flag3,
    output reg [3:0]  cfb_tag3,
    output reg        cfb_valid3
);

always @(posedge clk) begin
    if (rst) begin
        cfb_flag1  <= 8'h0;
        cfb_tag1   <= 4'h0;
        cfb_valid1 <= 1'b0;
        cfb_flag2  <= 8'h0;
        cfb_tag2   <= 4'h0;
        cfb_valid2 <= 1'b0;
        cfb_flag3  <= 8'h0;
        cfb_tag3   <= 4'h0;
        cfb_valid3 <= 1'b0;
    end else begin
        cfb_flag1  <= flag1_in;
        cfb_tag1   <= tag1_in;
        cfb_valid1 <= valid1_in;
        cfb_flag2  <= flag2_in;
        cfb_tag2   <= tag2_in;
        cfb_valid2 <= valid2_in;
        cfb_flag3  <= flag3_in;
        cfb_tag3   <= tag3_in;
        cfb_valid3 <= valid3_in;
    end
end

endmodule
