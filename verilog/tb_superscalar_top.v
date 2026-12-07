`timescale 1ns/1ps

module tb_superscalar_top;

reg clk;
reg rst;

// DUT
superscalar_top dut (
    .clk(clk),
    .rst(rst)
);

// Clock generation
always #5 clk = ~clk;

initial begin
    clk = 0;
    rst = 1;

    // reset active
    #20;
    rst = 0;

    // run simulation
    #500;

    $finish;
end

initial begin
    $dumpfile("superscalar.vcd");
    $dumpvars(0, tb_superscalar_top);
end

endmodule