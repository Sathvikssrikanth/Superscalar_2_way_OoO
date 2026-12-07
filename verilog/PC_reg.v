module PC_reg (
    input  wire        clk,
    input  wire        rst,

    input  wire        pc_en,

    input  wire        stall1,
    input  wire        stall2,

    input  wire        flush1,
    input  wire        flush2,

    input  wire [15:0] pc_in,
    output wire [15:0] pc_out,
    output wire [15:0] pc_incr
);

    reg [15:0] pc_reg;

    wire stall_global;
    wire flush_global;

    assign stall_global = stall1 | stall2;
    assign flush_global = flush1 | flush2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_reg <= 16'b0;
        end else begin
            if (flush_global) begin
                pc_reg <= pc_in;
            end else if (stall_global) begin
                // hold
            end else if (pc_en) begin
                pc_reg <= pc_in;
            end
        end
    end

    assign pc_out  = pc_reg;
    assign pc_incr = pc_out + 16'd4;

endmodule
