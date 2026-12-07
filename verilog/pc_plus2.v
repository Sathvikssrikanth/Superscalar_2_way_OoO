module pc_plus2 (
    input  wire [15:0] pc_in,
    output wire [15:0] pc_out
);

    assign pc_out = pc_in + 16'd2;

endmodule
