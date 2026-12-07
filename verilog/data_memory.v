module data_memory (
    input        clk,
    input        rst,
    input  [15:0] store_addr,
    input  [15:0] alu3_out,
    input         store,
    input         store_we,
    input  [15:0] store_data,
    output reg [15:0] dmem_read_data
);

reg [7:0] dmem [0:32];

wire [4:0] eff_addr;
wire [4:0] read_addr;

assign eff_addr  = store ? store_addr[4:0] : alu3_out[4:0];
assign read_addr = alu3_out[4:0];

integer i;

always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i <= 32; i = i + 1)
            dmem[i] <= i;
        dmem_read_data <= 16'h0;
    end else begin
        if (store_we) begin
            dmem[eff_addr]     <= store_data[15:8];
            dmem[eff_addr + 1] <= store_data[7:0];
        end
        dmem_read_data <= {dmem[read_addr], dmem[(read_addr + 1) % 32]};
    end
end

endmodule
