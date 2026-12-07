module cdb2 (
    input        clk,
    input        rst,
    input  [15:0] alu2_result,
    input  [3:0]  tag2_in,
    input         data_valid_2_in,
    output reg [15:0] alu_out_2,
    output reg [3:0]  instr_tag_2,
    output reg        data_valid_2
);

always @(posedge clk) begin
    if (rst) begin
        alu_out_2    <= 16'h0;
        instr_tag_2  <= 4'h0;
        data_valid_2 <= 1'b0;
    end else begin
        alu_out_2    <= alu2_result;
        instr_tag_2  <= tag2_in;
        data_valid_2 <= data_valid_2_in;
    end
end

endmodule
