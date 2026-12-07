module instruction_memory (
    input  wire [15:0] pc,
    output reg  [15:0] instr1_out,
    output reg  [15:0] instr2_out
);

    reg [7:0] imem [0:65535];

    initial begin : init_mem
        integer i;
        for (i = 0; i < 65536; i = i + 1)
            imem[i] = 8'h00;
        // and 
        imem[0]  = 8'h14;
        imem[1]  = 8'hC8;
        imem[2]  = 8'h13;
        imem[3]  = 8'h62;
        imem[4]  = 8'h1D;
        imem[5]  = 8'hC8;
//        imem[6]  = 8'h12;
//        imem[7]  = 8'hA8;
//        imem[8]  = 8'h18;
//        imem[9]  = 8'hF0;
//        imem[10] = 8'h1B;
//        imem[11] = 8'hB8;
        
//        // nand
//        imem[12]  = 8'h24;
//        imem[13]  = 8'hC8;
//        imem[14]  = 8'h23;
//        imem[15]  = 8'h60;
//        imem[16]  = 8'h2D;
//        imem[17]  = 8'hC8;
//        imem[18]  = 8'h22;
//        imem[19]  = 8'hA8;
//        imem[20]  = 8'h28;
//        imem[21]  = 8'hF0;
//        imem[22] = 8'h2B;
//        imem[23] = 8'hB8;
        
//        // And
//        imem[24]  = 8'h14;
//        imem[25]  = 8'hC8;
//        imem[26]  = 8'h13;
//        imem[27]  = 8'h60;
//        imem[28]  = 8'h1D;
//        imem[29]  = 8'hC8;
//        imem[30]  = 8'h12;
//        imem[31]  = 8'hA8;
//        imem[32]  = 8'h18;
//        imem[33]  = 8'hF0;
//        imem[34] = 8'h1B;
//        imem[35] = 8'hB8;
        
//        // Nand
//        imem[36]  = 8'h24;
//        imem[37]  = 8'hC8;
//        imem[38]  = 8'h23;
//        imem[39]  = 8'h60;
//        imem[40]  = 8'h2D;
//        imem[41]  = 8'hC8;
//        imem[42]  = 8'h22;
//        imem[43]  = 8'hA8;
//        imem[44]  = 8'h28;
//        imem[45]  = 8'hF0;
//        imem[46] = 8'h2B;
//        imem[47] = 8'hB8;
        
        
    end

    integer pc_v;

    always @(*) begin
        pc_v = pc;
        instr1_out = {imem[pc_v],     imem[pc_v + 1]};
        instr2_out = {imem[pc_v + 2], imem[pc_v + 3]};
    end

endmodule
