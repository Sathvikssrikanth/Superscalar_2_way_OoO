`timescale 1ns / 1ps

module dispatch_top(

    input  wire        clk,
    input  wire        reset,

    // Instruction 1
    input  wire [2:0]  rs1_1,
    input  wire [2:0]  rs2_1,
    input  wire [2:0]  rd_1,
    input  wire [15:0] imm1,
    input  wire [4:0]  alu1,
    input  wire [15:0] pc1,

    // Instruction 2
    input  wire [2:0]  rs1_2,
    input  wire [2:0]  rs2_2,
    input  wire [2:0]  rd_2,
    input  wire [15:0] imm2,
    input  wire [4:0]  alu2,
    input  wire [15:0] pc2,
    
    
    // To ROB 
    output reg        busy1_rob,
    output reg [15:0] pc1_rob,
    output reg [2:0]  rd1_rob,
    output reg [3:0]  rd1_tag_rob,
    output reg [7:0]  flag1_rob,
    output reg [3:0]  flag1_tag_rob,
    output reg [3:0]  waddr1_rob_disp,
    
    output reg        busy2_rob,
    output reg [15:0] pc2_rob,
    output reg [2:0]  rd2_rob,
    output reg [3:0]  rd2_tag_rob,
    output reg [7:0]  flag2_rob,
    output reg [3:0]  flag2_tag_rob,
    output reg [3:0]  waddr2_rob_disp,
    
    
    // To execution 
    output reg [97:0] issue_data1, 
    output reg [97:0] issue_data2, 
    output reg issue_valid1, 
    output reg issue_valid2, 
    
    //--------------------------------------------------
    // FROM EXECUTION
    //--------------------------------------------------
    
    input wire [15:0] alu_out_1,
    input wire [15:0] alu_out_2,
    
    input wire [3:0] instr_tag_1,
    input wire [3:0] instr_tag_2,
    
    input wire data_valid_1,
    input wire data_valid_2,
    
    //--------------------------------------------------
    // FROM ROB COMMIT
    //--------------------------------------------------
    
    input wire [2:0]  AR_dest_1,
    input wire [2:0]  AR_dest_2,
    
    input wire [15:0]  RR_1,
    input wire [15:0]  RR_2,
    
    input wire commit_1,
    input wire commit_2,
    
    output reg allow_fetch,
    
    input  [7:0]  cfb_flag1,
    input  [3:0]  cfb_tag1,
    input         cfb_valid1,
    input  [7:0]  cfb_flag2,
    input  [3:0]  cfb_tag2,
    input         cfb_valid2,
    input  [7:0]  cfb_flag3,
    input  [3:0]  cfb_tag3,
    input         cfb_valid3
    
    
    
    );


//----------------------------------------------------
// FLAG TYPE DETECTION
//----------------------------------------------------

wire flag_writer1;
wire flag_writer2;

wire adc_adz1;
wire adc_adz2;

assign flag_writer1 = 1'b0;
//    (alu1 == 5'd1)  ||
//    (alu1 == 5'd2)  ||
//    (alu1 == 5'd3)  ||
//    (alu1 == 5'd4)  ||
//    (alu1 == 5'd5)  ||
//    (alu1 == 5'd6)  ||
//    (alu1 == 5'd7)  ||
//    (alu2 == 5'd10) ||
//    (alu2 == 5'd11) ||
//    (alu2 == 5'd12) ||
//    (alu2 == 5'd13) ||
//    (alu2 == 5'd14);

assign flag_writer2 = 1'b0;
//    (alu2 == 5'd1)  ||
//    (alu2 == 5'd2)  ||
//    (alu2 == 5'd3)  ||
//    (alu2 == 5'd4)  ||
//    (alu2 == 5'd5)  ||
//    (alu2 == 5'd6)  ||
//    (alu2 == 5'd7)  ||
//    (alu2 == 5'd10) ||
//    (alu2 == 5'd11) ||
//    (alu2 == 5'd12) ||
//    (alu2 == 5'd13) ||
//    (alu2 == 5'd14);

//----------------------------------------------------
// ADC / ADZ OPCODES
// MODIFY THESE
//----------------------------------------------------

assign adc_adz1 =
    (alu1 == 5'd8) ||
    (alu1 == 5'd9);

assign adc_adz2 =
    (alu2 == 5'd8) ||
    (alu2 == 5'd9);
    //------------------------------------------------------------
    // ARF
    // [20]    -> busy
    // [19:4]  -> value
    // [3:0]   -> tag
    //------------------------------------------------------------

    reg [20:0] arf [0:7];

    //------------------------------------------------------------
    // RRF
    // [17]    -> busy
    // [16]    -> ready
    // [15:0]  -> value
    //------------------------------------------------------------

    reg [17:0] rrf [0:15];

    //------------------------------------------------------------
    // Reservation Station
    //
    // [97]      -> busy
    // [96]      -> ready
    // [95:91]   -> alu op
    // [90:75]   -> op1
    // [74:59]   -> op2
    // [58]      -> v1
    // [57]      -> v2
    // [56:53]   -> tag1
    // [52:49]   -> tag2
    // [48:45]   -> dest tag
    // [44:29]   -> imm
    // [28:13]   -> pc
    // [12:5]    -> flag 
    // [4:1]     -> flag_tag 
    // [0]       -> flag_valid
    //------------------------------------------------------------

    reg [97:0] RS [0:15];
    
    //------------------------------------------------------------
    // FLAG REGISTER
    // [12]    -> busy
    // [11:4]  -> flag value
    // [3:0]   -> tag
    //------------------------------------------------------------
    
    reg [12:0] flag_reg;
    

    reg [9:0]  rrf_flag[0:15];
    integer i;

    reg [3:0] free_tag1, free_tag2;
    reg [3:0] prev_tag1, prev_tag2;
    reg found1, found2;

    reg [3:0] rs_ptr1, rs_ptr2;
    reg rs_found1, rs_found2;

    //------------------------------------------------------------
    // Temporary Operand Variables
    //------------------------------------------------------------

    reg [15:0] op1_1, op2_1;
    reg [15:0] op1_2, op2_2;
    reg [7:0]  flag_1, flag_2;

    reg v1_1, v2_1, flag_valid1;
    reg v1_2, v2_2, flag_valid2;

    reg [3:0] tag1_1, tag2_1, flag_tag1;
    reg [3:0] tag1_2, tag2_2, flag_tag2;

    reg ready1, ready2;
    
    // ROB 
    reg [3:0] rob_tail;

    
    
    // Execution issue 
    integer j;
    reg found_issue1;
    reg found_issue2;
    reg [3:0] issue_ptr1;
    reg [3:0] issue_ptr2;
    
    reg rs_full;
    
    //------------------------------------------------------------
    // Main Logic
    //------------------------------------------------------------

    always @(posedge clk)
    begin

        //--------------------------------------------------------
        // RESET
        //--------------------------------------------------------

        if(reset) begin

            arf[0] <= {1'b0 , 16'd0, 4'd0};
            arf[1] <= {1'b0 , 16'd1, 4'd0};
            arf[2] <= {1'b0 , 16'd2, 4'd0};
            arf[3] <= {1'b0 , 16'd3, 4'd0};
            arf[4] <= {1'b0 , 16'd4, 4'd0};
            arf[5] <= {1'b0 , 16'd5, 4'd0};
            arf[6] <= {1'b0 , 16'd6, 4'd0};
            arf[7] <= {1'b0 , 16'd7, 4'd0};

            for(i=0;i<16;i=i+1) begin
                rrf[i] <= 18'd0;
                RS[i]  <= 98'd0;
                rrf_flag[i] <= 10'd0;
            end
            
            flag_reg <= 13'b0;
            
          
            
            rob_tail <= 4'd0;

            flag_tag1 <= 4'd0;
            flag_tag2 <=4'd0;
            flag_1    <=8'b0;
            flag_2    <=8'd0;
            
            allow_fetch <= 1'b1;
            
            
        end

            
            
        //--------------------------------------------------------
        // DISPATCH
        //--------------------------------------------------------

        else if((pc1 != pc2) && (allow_fetch ==1'b1)) begin
        
        //--------------------------------------------------------
        // CHECK IF RS FULL
        //--------------------------------------------------------
        
        rs_full = 1'b1;
        
        for(i=0;i<16;i=i+1) begin
        
            if(RS[i][97] == 1'b0)
                rs_full = 1'b0;
        
        end
        
        if(rs_full)
            begin
            allow_fetch <= 1'b0;
            end
        else begin
            allow_fetch <= 1'b1;
            end
            //--------------------------------------------------------
            // EXECUTION WRITEBACK 1
            //--------------------------------------------------------
            
            if(data_valid_1) begin
            
                //------------------------------------
                // Update RRF
                //------------------------------------
            
                rrf[instr_tag_1][16:1] <= alu_out_1;
                rrf[instr_tag_1][0]   <= 1'b1;
            
                //------------------------------------
                // Wakeup Reservation Station
                //------------------------------------
            
                for(i=0;i<16;i=i+1) begin
            
                    //--------------------------------
                    // Source 1 match
                    //--------------------------------
            
                    if((RS[i][58] == 1'b0) &&
                       (RS[i][56:53] == instr_tag_1)) begin
            
                        RS[i][90:75] <= alu_out_1;
                        RS[i][58]    <= 1'b1;
            
                    end
            
                    //--------------------------------
                    // Source 2 match
                    //--------------------------------
            
                    if((RS[i][57] == 1'b0) &&
                       (RS[i][52:49] == instr_tag_1)) begin
            
                        RS[i][74:59] <= alu_out_1;
                        RS[i][57]    <= 1'b1;
            
                    end
                    //--------------------------------
                    // FLAG TAG MATCH
                    //--------------------------------
                    
                    if((RS[i][0] == 1'b0) &&
                       (RS[i][4:1] == instr_tag_1)) begin
                    
                        RS[i][12:5] <= alu_out_1[7:0];
                        RS[i][0]    <= 1'b1;
                    
                    end
                    
                    
                    //--------------------------------
                    // Update ready bit
                    //--------------------------------
            
                    if(
   (
    (RS[i][58] == 1'b1) ||
    (RS[i][56:53] == instr_tag_1)
   )
   &&
   (
    (RS[i][57] == 1'b1) ||
    (RS[i][52:49] == instr_tag_1)
   )
   &&
   (
    (RS[i][0] == 1'b1) ||
    (RS[i][4:1] == instr_tag_1)
   )
  ) begin
            
                        RS[i][96] <= 1'b1;
            
                    end
            
                end
            
            end
            
            //--------------------------------------------------------
            // EXECUTION WRITEBACK 2
            //--------------------------------------------------------
            
            if(data_valid_2) begin
            
                rrf[instr_tag_2][16:1] <= alu_out_2;
                rrf[instr_tag_2][0]   <= 1'b1;
            
                for(i=0;i<16;i=i+1) begin
            
                    if((RS[i][58] == 1'b0) &&
                       (RS[i][56:53] == instr_tag_2)) begin
            
                        RS[i][90:75] <= alu_out_2;
                        RS[i][58]    <= 1'b1;
            
                    end
            
                    if((RS[i][57] == 1'b0) &&
                       (RS[i][52:49] == instr_tag_2)) begin
            
                        RS[i][74:59] <= alu_out_2;
                        RS[i][57]    <= 1'b1;
            
                    end
            
                    if(
   (
    (RS[i][58] == 1'b1) ||
    (RS[i][56:53] == instr_tag_2)
   )
   &&
   (
    (RS[i][57] == 1'b1) ||
    (RS[i][52:49] == instr_tag_2)
   )
   &&
   (
    (RS[i][0] == 1'b1) ||
    (RS[i][4:1] == instr_tag_2)
   )
  ) begin
            
                        RS[i][96] <= 1'b1;
            
                    end           
                end
            
            end 
            
            //--------------------------------------------------------
            // FLAG WRITEBACK 1
            //--------------------------------------------------------
            
            if(cfb_valid1) begin
            
                //------------------------------------
                // Update FLAG RRF
                //------------------------------------
            
                rrf_flag[cfb_tag1][8:1] <= cfb_flag1;
                rrf_flag[cfb_tag1][0]   <= 1'b1;
            
                //------------------------------------
                // Wakeup RS FLAG OPERANDS
                //------------------------------------
            
                for(i=0;i<16;i=i+1) begin
            
                    //--------------------------------
                    // Flag tag match
                    //--------------------------------
            
                    if((RS[i][0] == 1'b0) &&
                       (RS[i][4:1] == cfb_tag1)) begin
            
                        RS[i][12:5] <= cfb_flag1;
                        RS[i][0]    <= 1'b1;
            
                    end
            
                    //--------------------------------
                    // Update RS ready bit
                    //--------------------------------
            
                    if(
                       (RS[i][58] == 1'b1)
                       &&
                       (RS[i][57] == 1'b1)
                       &&
                       (
                         (RS[i][0] == 1'b1) ||
                         (RS[i][4:1] == cfb_tag1)
                       )
                      ) begin
            
                        RS[i][96] <= 1'b1;
            
                    end
            
                end
            
            end
            
            
            //--------------------------------------------------------
            // FLAG WRITEBACK 2
            //--------------------------------------------------------
            
            if(cfb_valid2) begin
            
                //------------------------------------
                // Update FLAG RRF
                //------------------------------------
            
                rrf_flag[cfb_tag2][8:1] <= cfb_flag2;
                rrf_flag[cfb_tag2][0]   <= 1'b1;
            
                //------------------------------------
                // Wakeup RS FLAG OPERANDS
                //------------------------------------
            
                for(i=0;i<16;i=i+1) begin
            
                    //--------------------------------
                    // Flag tag match
                    //--------------------------------
            
                    if((RS[i][0] == 1'b0) &&
                       (RS[i][4:1] == cfb_tag2)) begin
            
                        RS[i][12:5] <= cfb_flag2;
                        RS[i][0]    <= 1'b1;
            
                    end
            
                    //--------------------------------
                    // Update RS ready bit
                    //--------------------------------
            
                    if(
                       (RS[i][58] == 1'b1)
                       &&
                       (RS[i][57] == 1'b1)
                       &&
                       (
                         (RS[i][0] == 1'b1) ||
                         (RS[i][4:1] == cfb_tag2)
                       )
                      ) begin
            
                        RS[i][96] <= 1'b1;
            
                    end
            
                end
            
            end
            
            
            //--------------------------------------------------------
            // FLAG WRITEBACK 3
            //--------------------------------------------------------
            
            if(cfb_valid3) begin
            
                //------------------------------------
                // Update FLAG RRF
                //------------------------------------
            
                rrf_flag[cfb_tag3][8:1] <= cfb_flag3;
                rrf_flag[cfb_tag3][0]   <= 1'b1;
            
                //------------------------------------
                // Wakeup RS FLAG OPERANDS
                //------------------------------------
            
                for(i=0;i<16;i=i+1) begin
            
                    //--------------------------------
                    // Flag tag match
                    //--------------------------------
            
                    if((RS[i][0] == 1'b0) &&
                       (RS[i][4:1] == cfb_tag3)) begin
            
                        RS[i][12:5] <= cfb_flag3;
                        RS[i][0]    <= 1'b1;
            
                    end
            
                    //--------------------------------
                    // Update RS ready bit
                    //--------------------------------
            
                    if(
                       (RS[i][58] == 1'b1)
                       &&
                       (RS[i][57] == 1'b1)
                       &&
                       (
                         (RS[i][0] == 1'b1) ||
                         (RS[i][4:1] == cfb_tag3)
                       )
                      ) begin
            
                        RS[i][96] <= 1'b1;
            
                    end
            
                end
            
            end


            //--------------------------------------------------------
            // ROB COMMIT 1
            //--------------------------------------------------------
            
            if(commit_1) begin
            
                //------------------------------------
                // Only commit if ARF still maps
                // to this physical register
                //------------------------------------
            
                //if(arf[AR_dest_1][3:0] == RR_1) begin
            
                    arf[AR_dest_1][20]   <= 1'b0;
                    arf[AR_dest_1][19:4] <= RR_1;
                    arf[AR_dest_1][3:0]  <= 4'd0;
            
               // end

            //------------------------------------
            // Free physical register
            //------------------------------------
        
            rrf[RR_1][17] <= 1'b0;
            rrf[RR_1][0] <= 1'b0;
            
            if(flag_reg[3:0] == RR_1) begin
                flag_reg[12]   <= 1'b0;
                flag_reg[11:4] <= rrf_flag[RR_1][8:1];
                flag_reg[3:0]  <= 4'd0;end

end
            
            //--------------------------------------------------------
            // ROB COMMIT 2
            //--------------------------------------------------------
            
            if(commit_2) begin
            
               // if(arf[AR_dest_2][3:0] == RR_2) begin
            
                    arf[AR_dest_2][20]   <= 1'b0;
                    arf[AR_dest_2][19:4] <= RR_2;
                    arf[AR_dest_2][3:0]  <= 4'd0;
            
               // end
            
                rrf[RR_2][17] <= 1'b0;
                rrf[RR_2][0] <= 1'b0;
                
                if(flag_reg[3:0] == RR_2) begin
                    flag_reg[12]   <= 1'b0;
                    flag_reg[11:4] <= rrf_flag[RR_2][8:1];
                    flag_reg[3:0]  <= 4'd0;end
            
            end
            
            
            //----------------------------------------------------
            // Find Free Physical Tag 1
            //----------------------------------------------------

            found1 = 0;
            for(i=1;i<16;i=i+1) begin

                if((rrf[i][17] == 0) && (found1 == 0)) begin

                    free_tag1 = i;
                    found1 = 1;

                end

            end

            //----------------------------------------------------
            // Find Free Physical Tag 2
            //----------------------------------------------------

            found2 = 0;
            for(i=1;i<16;i=i+1) begin

                if((rrf[i][17] == 0) &&
                   (i != free_tag1) &&
                   (found2 == 0)) begin

                    free_tag2 = i;
                    found2 = 1;

                end

            end

            //----------------------------------------------------
            // Find Free RS Entry 1
            //----------------------------------------------------

            rs_found1 = 0;
            for(i=0;i<16;i=i+1) begin

                if((RS[i][97] == 0) && (rs_found1 == 0)) begin

                    rs_ptr1 = i;
                    rs_found1 = 1;

                end

            end

            //----------------------------------------------------
            // Find Free RS Entry 2
            //----------------------------------------------------

            rs_found2 = 0;
            for(i=0;i<16;i=i+1) begin

                if((RS[i][97] == 0) &&
                   (i != rs_ptr1) &&
                   (rs_found2 == 0)) begin

                    rs_ptr2 = i;
                    rs_found2 = 1;

                end

            end

            //----------------------------------------------------
            // Instruction 1 Source 1
            //----------------------------------------------------
            if(arf[rs1_1][20] == 0) begin

                v1_1   = 1'b1;
                op1_1  = arf[rs1_1][19:4];
                tag1_1 = 4'd0;

            end

            else begin

                v1_1   = 1'b0;
                op1_1  = 16'd0;
                tag1_1 = arf[rs1_1][3:0];

            end

            //----------------------------------------------------
            // Instruction 1 Source 2
            //----------------------------------------------------

            if(arf[rs2_1][20] == 0) begin

                v2_1   = 1'b1;
                op2_1  = arf[rs2_1][19:4];
                tag2_1 = 4'd0;

            end

            else begin

                v2_1   = 1'b0;
                op2_1  = 16'd0;
                tag2_1 = arf[rs2_1][3:0];

            end

            //----------------------------------------------------
            // Rename Instruction 1
            //----------------------------------------------------

            if(rd_1 != 0) begin

                arf[rd_1][20]  <= 1'b1;
                arf[rd_1][3:0] <= free_tag1;

                rrf[free_tag1][17] <= 1'b1;
                rrf[free_tag1][0] <= 1'b0;

            end
            
            //----------------------------------------------------
            // Flag for instruction 1
            //----------------------------------------------------
            
            prev_tag1 <= free_tag1;
            prev_tag2 <= free_tag2;
            
            //----------------------------------------------------
            // FLAG RENAME FOR INSTRUCTION 1
            //----------------------------------------------------
            
           //----------------------------------------------------
// FLAG HANDLING FOR INSTRUCTION 1
//----------------------------------------------------

if(adc_adz1) begin

    //--------------------------------
    // ADC/ADZ consumes previous flags
    //--------------------------------

    if(flag_reg[12] == 0) begin

        flag_valid1 = 1'b1;
        flag_1      = flag_reg[11:4];
        flag_tag1   = 4'd0;

    end

    else begin

        flag_valid1 = 1'b0;
        flag_1      = 8'd0;
        flag_tag1   = flag_reg[3:0];

    end

end

else if(flag_writer1) begin

    //--------------------------------
    // Instruction WRITES flags
    //--------------------------------

    flag_valid1 = 1'b0;
    flag_tag1   = free_tag1;
    flag_1      = 8'd0;

    //--------------------------------
    // Allocate speculative flag entry
    //--------------------------------

    rrf_flag[free_tag1][9] <= 1'b1;
    rrf_flag[free_tag1][0] <= 1'b0;

    //--------------------------------
    // Rename architectural flags
    //--------------------------------

    flag_reg[12]  <= 1'b1;
    flag_reg[3:0] <= free_tag1;

end

else begin

    //--------------------------------
    // Instruction does not use flags
    //--------------------------------

    flag_valid1 = 1'b1;
    flag_1      = 8'd0;
    flag_tag1   = 4'd0;

end
                
                
            
            
            //----------------------------------------------------
            // Instruction 2 Source 1
            //----------------------------------------------------

            if(rs1_2 == rd_1 && rd_1 != 0) begin

                v1_2   = 1'b0;
                op1_2  = 16'd0;
                tag1_2 = free_tag1;

            end

            else if(arf[rs1_2][20] == 0) begin

                v1_2   = 1'b1;
                op1_2  = arf[rs1_2][19:4];
                tag1_2 = 4'd0;

            end

            else begin

                v1_2   = 1'b0;
                op1_2  = 16'd0;
                tag1_2 = arf[rs1_2][3:0];

            end

            //----------------------------------------------------
            // Instruction 2 Source 2
            //----------------------------------------------------

            if(rs2_2 == rd_1 && rd_1 != 0) begin

                v2_2   = 1'b0;
                op2_2  = 16'd0;
                tag2_2 = free_tag1;

            end

            else if(arf[rs2_2][20] == 0) begin

                v2_2   = 1'b1;
                op2_2  = arf[rs2_2][19:4];
                tag2_2 = 4'd0;

            end

            else begin

                v2_2   = 1'b0;
                op2_2  = 16'd0;
                tag2_2 = arf[rs2_2][3:0];

            end

            //----------------------------------------------------
            // Rename Instruction 2
            //----------------------------------------------------

            if(rd_2 != 0) begin

                arf[rd_2][20]  <= 1'b1;
                arf[rd_2][3:0] <= free_tag2;

                rrf[free_tag2][17] <= 1'b1;
                rrf[free_tag2][0] <= 1'b0;

            end
            
            //----------------------------------------------------
            // FLAG RENAME FOR INSTRUCTION 2
            //----------------------------------------------------
            
            if((alu1 ==5'd1) || (alu1 == 5'd2)|| (alu1 == 5'd3)||
               (alu1 == 5'd4)|| (alu1 == 5'd5)|| (alu1 == 5'd6)||
               (alu1 == 5'd7)|| (alu1 == 5'd10)|| (alu1 == 5'd11)||
               (alu1 == 5'd12)|| (alu1 == 5'd13)|| (alu1 == 5'd14)) begin
            
                //--------------------------------
                // Instruction WRITES flags
                //--------------------------------
            
                flag_valid2 = 1'b0;
                flag_tag2   = free_tag1; // free_tag1 because 2nd instruction depends on 1st
                flag_2      = 8'd0;
            
                //--------------------------------
                // Rename architectural flags
                //--------------------------------
            
                flag_reg[12]  <= 1'b1;
                flag_reg[3:0] <= free_tag1;
            
            end
            
            else begin
            
                //--------------------------------
                // Instruction READS current flags
                //--------------------------------
            
                if(flag_reg[12] == 0) begin
            
                    flag_valid2 = 1'b1;
                    flag_2      = flag_reg[11:4];
                    flag_tag2   = 4'd0;
            
                end
            
                else begin
            
                    flag_valid2 = 1'b1;
                    flag_2      = 8'd0;
                    flag_tag2   = flag_reg[3:0];
            
                end
            
            end

            //----------------------------------------------------
            // Ready Bits
            //----------------------------------------------------

            ready1 = v1_1 & v2_1 & flag_valid1;
            ready2 = v1_2 & v2_2 & flag_valid2;

            //----------------------------------------------------
            // Write RS Entry 1
            //----------------------------------------------------

            RS[rs_ptr1][97]    <= 1'b1;
            RS[rs_ptr1][96]    <= ready1;
            RS[rs_ptr1][95:91] <= alu1;

            RS[rs_ptr1][90:75] <= op1_1;
            RS[rs_ptr1][74:59] <= op2_1;

            RS[rs_ptr1][58]    <= v1_1;
            RS[rs_ptr1][57]    <= v2_1;

            RS[rs_ptr1][56:53] <= tag1_1;
            RS[rs_ptr1][52:49] <= tag2_1;

            RS[rs_ptr1][48:45] <= free_tag1;

            RS[rs_ptr1][44:29] <= imm1;
            RS[rs_ptr1][28:13] <= pc1;
            
            RS[rs_ptr1][12:5] <= flag_1;
            RS[rs_ptr1][4:1]  <= flag_tag1;
            RS[rs_ptr1][0]    <= flag_valid1;

            //----------------------------------------------------
            // Write RS Entry 2
            //----------------------------------------------------

            RS[rs_ptr2][97]    <= 1'b1;
            RS[rs_ptr2][96]    <= ready2;
            RS[rs_ptr2][95:91] <= alu2;

            RS[rs_ptr2][90:75] <= op1_2;
            RS[rs_ptr2][74:59] <= op2_2;

            RS[rs_ptr2][58]    <= v1_2;
            RS[rs_ptr2][57]    <= v2_2;

            RS[rs_ptr2][56:53] <= tag1_2;
            RS[rs_ptr2][52:49] <= tag2_2;

            RS[rs_ptr2][48:45] <= free_tag2;

            RS[rs_ptr2][44:29] <= imm2;
            RS[rs_ptr2][28:13] <= pc2;
            
            RS[rs_ptr2][12:5] <= flag_2;
            RS[rs_ptr2][4:1]  <= flag_tag2;
            RS[rs_ptr2][0]    <= flag_valid2;

            //----------------------------------------------------
            // ROB Entry 1
            //----------------------------------------------------
            
            busy1_rob       <= 1'b1;
            pc1_rob         <= pc1;
            
            rd1_rob         <= rd_1;
            rd1_tag_rob     <= free_tag1;
            
            flag1_rob       <= flag_1;
            flag1_tag_rob   <= flag_tag1;
            
            waddr1_rob_disp <= rob_tail;
            
            
            //----------------------------------------------------
            // ROB Entry 2
            //----------------------------------------------------
            
            busy2_rob       <= 1'b1;
            pc2_rob         <= pc2;
            
            rd2_rob         <= rd_2;
            rd2_tag_rob     <= free_tag2;
            
            flag2_rob       <= flag_2;
            flag2_tag_rob   <= flag_tag2;
            
            waddr2_rob_disp <= rob_tail + 1;
            
            
            // ROB Address Incrementer 
            rob_tail <= rob_tail + 2;
        end

    end



    // Issue logic 
    always @(posedge clk)
    begin

    //----------------------------------------
    // RESET
    //----------------------------------------

    if(reset) begin

        issue_valid1 <= 1'b0;
        issue_valid2 <= 1'b0;

        issue_data1  <= 98'd0;
        issue_data2  <= 98'd0;

    end

    //----------------------------------------
    // ISSUE LOGIC
    //----------------------------------------

    else begin

        //------------------------------------
        // Default outputs
        //------------------------------------

        issue_valid1 <= 1'b0;
        issue_valid2 <= 1'b0;

        issue_data1  <= 98'd0;
        issue_data2  <= 98'd0;

        found_issue1 = 0;
        found_issue2 = 0;

        //------------------------------------
        // Find first ready instruction
        //------------------------------------

        for(j=0; j<16; j=j+1) begin

            if((RS[j][97] == 1'b1) &&     // busy
               (RS[j][96] == 1'b1) &&     // ready
               (found_issue1 == 0)) begin

                issue_ptr1 = j;
                found_issue1 = 1;
                RS[j][96] = 1'b0;   //Ready is 0 

            end

        end

        //------------------------------------
        // Find second ready instruction
        //------------------------------------

        for(j=0; j<16; j=j+1) begin

            if((RS[j][97] == 1'b1) &&
               (RS[j][96] == 1'b1) &&
               (j != issue_ptr1) &&
               (found_issue2 == 0)) begin

                issue_ptr2 = j;
                found_issue2 = 1;
                RS[j][96] = 1'b0;   //Ready is 0 

            end

        end

        //------------------------------------
        // Issue instruction 1
        //------------------------------------

        if(found_issue1) begin

            issue_valid1 <= 1'b1;
            issue_data1  <= RS[issue_ptr1];

            // Remove from RS
            RS[issue_ptr1][97] <= 1'b0;

        end

        //------------------------------------
        // Issue instruction 2
        //------------------------------------

        if(found_issue2) begin

            issue_valid2 <= 1'b1;
            issue_data2  <= RS[issue_ptr2];

            // Remove from RS
            RS[issue_ptr2][97] <= 1'b0;

        end

    end

end
endmodule