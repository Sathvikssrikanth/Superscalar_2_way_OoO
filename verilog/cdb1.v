module cdb1 (
    input        clk,
    input        rst,
    input  [15:0] alu1_result,
    input  [3:0]  tag1_in,
    input         data_valid_1_in,
    output reg [15:0] alu_out_1,
    output reg [3:0]  instr_tag_1,
    output reg        data_valid_1
);

always @(posedge clk) begin
    if (rst) begin
        alu_out_1    <= 16'h0;
        instr_tag_1  <= 4'h0;
        data_valid_1 <= 1'b0;
    end else begin
        alu_out_1    <= alu1_result;
        instr_tag_1  <= tag1_in;
        data_valid_1 <= data_valid_1_in;
    end
end

endmodule
