module pipeline_reg2 (
    input  wire        clk,
    input  wire        reset,

    input  wire [15:0] pc1_d,
    input  wire [15:0] pc2_d,

    input  wire [2:0]  A1_1_d,
    input  wire [2:0]  A2_1_d,
    input  wire [2:0]  A3_1_d,
    input  wire [15:0] imm_1_d,
    input  wire [1:0]  pc_src_1_d,
    input  wire        pc_en_1_d,
    input  wire [4:0]  alu_control_1_d,
    input  wire        mem_write_1_d,

    input  wire [2:0]  A1_2_d,
    input  wire [2:0]  A2_2_d,
    input  wire [2:0]  A3_2_d,
    input  wire [15:0] imm_2_d,
    input  wire [1:0]  pc_src_2_d,
    input  wire        pc_en_2_d,
    input  wire [4:0]  alu_control_2_d,
    input  wire        mem_write_2_d,

    input  wire        flush,

    output wire [15:0] pc1_dp,
    output wire [15:0] pc2_dp,

    output wire [2:0]  A1_1_dp,
    output wire [2:0]  A2_1_dp,
    output wire [2:0]  A3_1_dp,
    output wire [15:0] imm_1_dp,
    output wire [1:0]  pc_src_1_dp,
    output wire        pc_en_1_dp,
    output wire [4:0]  alu_control_1_dp,
    output wire        mem_write_1_dp,

    output wire [2:0]  A1_2_dp,
    output wire [2:0]  A2_2_dp,
    output wire [2:0]  A3_2_dp,
    output wire [15:0] imm_2_dp,
    output wire [1:0]  pc_src_2_dp,
    output wire        pc_en_2_dp,
    output wire [4:0]  alu_control_2_dp,
    output wire        mem_write_2_dp
);

    reg [15:0] pc1_t;
    reg [15:0] pc2_t;

    reg [2:0]  A1_1_t;
    reg [2:0]  A2_1_t;
    reg [2:0]  A3_1_t;
    reg [2:0]  A1_2_t;
    reg [2:0]  A2_2_t;
    reg [2:0]  A3_2_t;

    reg [15:0] imm_1_t;
    reg [15:0] imm_2_t;

    reg [1:0]  pc_src_1_t;
    reg [1:0]  pc_src_2_t;
    reg        pc_en_1_t;
    reg        pc_en_2_t;

    reg [4:0]  alu_control_1_t;
    reg [4:0]  alu_control_2_t;

    reg        mem_write_1_t;
    reg        mem_write_2_t;

    always @(posedge clk) begin
        if (reset) begin
            pc1_t           <= 16'b0;
            pc2_t           <= 16'b0;
            A1_1_t          <= 3'b0;
            A2_1_t          <= 3'b0;
            A3_1_t          <= 3'b0;
            A1_2_t          <= 3'b0;
            A2_2_t          <= 3'b0;
            A3_2_t          <= 3'b0;
            imm_1_t         <= 16'b0;
            imm_2_t         <= 16'b0;
            pc_src_1_t      <= 2'b0;
            pc_src_2_t      <= 2'b0;
            pc_en_1_t       <= 1'b0;
            pc_en_2_t       <= 1'b0;
            alu_control_1_t <= 5'b0;
            alu_control_2_t <= 5'b0;
            mem_write_1_t   <= 1'b0;
            mem_write_2_t   <= 1'b0;
        end else if (flush) begin
            pc1_t           <= 16'b0;
            pc2_t           <= 16'b0;
            A1_1_t          <= 3'b0;
            A2_1_t          <= 3'b0;
            A3_1_t          <= 3'b0;
            A1_2_t          <= 3'b0;
            A2_2_t          <= 3'b0;
            A3_2_t          <= 3'b0;
            imm_1_t         <= 16'b0;
            imm_2_t         <= 16'b0;
            pc_src_1_t      <= 2'b0;
            pc_src_2_t      <= 2'b0;
            pc_en_1_t       <= 1'b0;
            pc_en_2_t       <= 1'b0;
            alu_control_1_t <= 5'b0;
            alu_control_2_t <= 5'b0;
            mem_write_1_t   <= 1'b0;
            mem_write_2_t   <= 1'b0;
        end else begin
            pc1_t           <= pc1_d;
            pc2_t           <= pc2_d;
            A1_1_t          <= A1_1_d;
            A2_1_t          <= A2_1_d;
            A3_1_t          <= A3_1_d;
            A1_2_t          <= A1_2_d;
            A2_2_t          <= A2_2_d;
            A3_2_t          <= A3_2_d;
            imm_1_t         <= imm_1_d;
            imm_2_t         <= imm_2_d;
            pc_src_1_t      <= pc_src_1_d;
            pc_src_2_t      <= pc_src_2_d;
            pc_en_1_t       <= pc_en_1_d;
            pc_en_2_t       <= pc_en_2_d;
            alu_control_1_t <= alu_control_1_d;
            alu_control_2_t <= alu_control_2_d;
            mem_write_1_t   <= mem_write_1_d;
            mem_write_2_t   <= mem_write_2_d;
        end
    end

    assign pc1_dp           = pc1_t;
    assign pc2_dp           = pc2_t;
    assign A1_1_dp          = A1_1_t;
    assign A2_1_dp          = A2_1_t;
    assign A3_1_dp          = A3_1_t;
    assign A1_2_dp          = A1_2_t;
    assign A2_2_dp          = A2_2_t;
    assign A3_2_dp          = A3_2_t;
    assign imm_1_dp         = imm_1_t;
    assign imm_2_dp         = imm_2_t;
    assign pc_src_1_dp      = pc_src_1_t;
    assign pc_src_2_dp      = pc_src_2_t;
    assign pc_en_1_dp       = pc_en_1_t;
    assign pc_en_2_dp       = pc_en_2_t;
    assign alu_control_1_dp = alu_control_1_t;
    assign alu_control_2_dp = alu_control_2_t;
    assign mem_write_1_dp   = mem_write_1_t;
    assign mem_write_2_dp   = mem_write_2_t;

endmodule
