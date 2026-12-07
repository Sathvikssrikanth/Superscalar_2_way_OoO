module branch_predictor (
    input        clk,
    input        rst,
    input  [15:0] pc,
    input  [15:0] incr_pc,
    input         branch_ex,
    input         branch,
    input  [15:0] pc_out,
    input  [15:0] pc_imm2,
    input  [15:0] alu1_b,
    output [15:0] bp_pc,
    output [15:0] speculation_pc,
    output        speculation,
    output        mispredicted,
    output        mispredicted_nt,
    output [15:0] mispredicted_pc
);

reg [1:0]  history_bit [0:15];
reg [15:0] bta         [0:15];
reg        bta_valid   [0:15];

reg        predict_taken;
reg [15:0] predict_target_addr;

reg [2:0]  predict_pipe;
wire       predict_taken_ex;

reg        speculation_reg;
reg [15:0] speculation_pc_reg;

wire mispredicted_i;
wire mispredicted_nt_i;

integer ip;
    integer i;

always @(posedge clk) begin

    if (rst) begin
        for (i = 0; i < 16; i = i + 1) begin
            history_bit[i] <= 2'b01;
            bta_valid[i]   <= 1'b0;
        end
    end else if (branch_ex) begin
        ip = pc_out[4:1];
        bta[ip]       <= pc_imm2;
        bta_valid[ip] <= 1'b1;
        if (branch) begin
            case (history_bit[ip])
                2'b00:   history_bit[ip] <= 2'b01;
                2'b01:   history_bit[ip] <= 2'b11;
                2'b10:   history_bit[ip] <= 2'b11;
                default: history_bit[ip] <= 2'b11;
            endcase
        end else begin
            case (history_bit[ip])
                2'b11:   history_bit[ip] <= 2'b10;
                2'b10:   history_bit[ip] <= 2'b00;
                2'b01:   history_bit[ip] <= 2'b00;
                default: history_bit[ip] <= 2'b00;
            endcase
        end
    end
end

always @(*) begin
    ip = pc[4:1];
    if (history_bit[ip][1] && bta_valid[ip]) begin
        predict_taken       = 1'b1;
        predict_target_addr = bta[ip];
    end else begin
        predict_taken       = 1'b0;
        predict_target_addr = 16'h0;
    end
end

always @(posedge clk) begin
    if (rst) begin
        predict_pipe <= 3'b0;
    end else begin
        predict_pipe[0] <= predict_taken;
        predict_pipe[1] <= predict_pipe[0];
        predict_pipe[2] <= predict_pipe[1];
    end
end

assign predict_taken_ex = predict_pipe[2];

always @(posedge clk) begin
    if (rst) begin
        speculation_reg    <= 1'b0;
        speculation_pc_reg <= 16'h0;
    end else if (branch_ex) begin
        speculation_reg <= 1'b0;
    end else if (predict_taken) begin
        speculation_reg    <= 1'b1;
        speculation_pc_reg <= pc;
    end
end

assign mispredicted_i    = branch_ex & (predict_taken_ex ^ branch);
assign mispredicted_nt_i = branch_ex & predict_taken_ex & (~branch);

assign bp_pc          = predict_taken ? predict_target_addr : incr_pc;
assign speculation_pc = speculation_pc_reg;
assign speculation    = speculation_reg;
assign mispredicted    = mispredicted_i;
assign mispredicted_nt = mispredicted_nt_i;
assign mispredicted_pc = mispredicted_i ? pc_out : 16'h0;

endmodule
