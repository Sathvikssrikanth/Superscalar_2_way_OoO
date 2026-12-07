module pipeline_reg1 (
    input  wire        clk,
    input  wire        reset,

    input  wire [15:0] pc1_f,
    input  wire [15:0] I1_f,
    input  wire [15:0] I2_f,
    input  wire [15:0] pc2_f,

    input  wire        stall1,
    input  wire        stall2,
    input  wire        flush,

    output wire [15:0] pc1_d,
    output wire [15:0] I1_d,
    output wire [15:0] I2_d,
    output wire [15:0] pc2_d
);

    reg [15:0] pc1_t;
    reg [15:0] I1_t;
    reg [15:0] I2_t;
    reg [15:0] pc2_t;

    always @(posedge clk) begin
        if (reset) begin
            pc1_t <= 16'b0;
            I1_t  <= 16'b0;
            I2_t  <= 16'b0;
            pc2_t <= 16'b0;
        end else if (flush) begin
            pc1_t <= 16'b0;
            I1_t  <= 16'b0;
            I2_t  <= 16'b0;
            pc2_t <= 16'b0;
        end else if (stall1 || stall2) begin
            pc1_t <= pc1_t;
            I1_t  <= I1_t;
            I2_t  <= I2_t;
            pc2_t <= pc2_t;
        end else begin
            pc1_t <= pc1_f;
            I1_t  <= I1_f;
            I2_t  <= I2_f;
            pc2_t <= pc2_f;
        end
    end

    assign pc1_d = pc1_t;
    assign I1_d  = I1_t;
    assign I2_d  = I2_t;
    assign pc2_d = pc2_t;

endmodule
