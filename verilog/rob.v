/*
// ============================================================
// ROB  -  Reorder Buffer  (16 entries, dual-dispatch/dual-commit)
// Fields per entry:
//   busy (1)         : entry is occupied
//   ip   (16)        : PC of the instruction
//   ar_dest (3)      : architectural register destination (ARF)
//   rr_tag  (4)      : rename register tag (CDB/CFB matching)
//   wb_data (16)     : writeback value (from CDB or ALU3)
//   wb_valid (1)     : internal - wb_data has been filled
//   spec    (1)      : instruction is behind an unresolved branch
//   spec_branch_pc(16): PC of the branch this entry is speculative under
//   flag_reg (8)     : current flag state at dispatch
//   flag_tag (4)     : rename tag for the flag register
//   ren_flag (8)     : renamed flag register (updated by CFB)
//   branch  (1)      : this entry caused a misprediction
//   tag_branch (3)   : tag of branch this entry depends on
//   store   (1)      : store instruction (commits to store buffer)
//   store_addr (16)  : effective memory address (for store)
//   ready   (1)      : entry is complete and ready to commit
// CHANGES in this version (BUG 12 fix):
//   - spec1_rob / spec2_rob inputs REMOVED.
//     Speculation is now derived internally from the branch predictor
//     outputs: speculation (std_logic) and speculation_pc (16-bit).
//     Any instruction dispatched while speculation='1' is marked
//     speculative and linked to the branch at speculation_pc.
//   - On correct branch resolution (branch1_in=1, misprediction=0)
//     all entries whose stored spec_branch_pc = the resolved branch PC
//     have their spec bit cleared.  This works for single-branch-in-
//     flight designs; for multi-branch extend with a tag counter.
//   - Flag commit outputs ADDED:
//       flag_out_1 / flag_tag_out_1 / flag_commit_1
//       flag_out_2 / flag_tag_out_2 / flag_commit_2
//     These carry t_ren_flag and t_flag_tag at head / head+1 so the
//     FARF can be updated on every commit (store or non-store).
// ============================================================

module rob (
    input  wire        clk,
    input  wire        rst,
    // ---- Dispatch from RS (2 instructions per cycle) ----------
    input  wire        busy1_rob,
    input  wire [15:0] pc1_rob,
    input  wire [2:0]  rd1_rob,          // AR_dest
    input  wire [3:0]  rd1_tag_rob,      // RR_tag
    input  wire [7:0]  flag1_rob,        // flag_reg at dispatch
    input  wire [3:0]  flag1_tag_rob,    // flag rename tag
    input  wire [3:0]  waddr1_rob_disp,  // ROB entry index
    input  wire        busy2_rob,
    input  wire [15:0] pc2_rob,
    input  wire [2:0]  rd2_rob,
    input  wire [3:0]  rd2_tag_rob,
    input  wire [7:0]  flag2_rob,
    input  wire [3:0]  flag2_tag_rob,
    input  wire [3:0]  waddr2_rob_disp,
    // ---- Branch Predictor : speculation state --------------------
    // speculation    : '1' while a taken-prediction is in-flight.
    //                  Any instruction dispatched in this window is
    //                  marked speculative in the ROB.
    // speculation_pc : PC of the branch instruction that is being
    //                  speculated on.  Stored per entry so the ROB
    //                  can clear spec precisely when that branch
    //                  resolves correctly at execute.
    input  wire        speculation,
    input  wire [15:0] speculation_pc,
    // ---- CDB1 : ALU1 result + branch info --------------------
    input  wire [15:0] alu_out_1,
    input  wire [3:0]  instr_tag_1,
    input  wire        data_valid_1,
    input  wire        branch1_in,          // ALU1 resolved a branch
    input  wire [2:0]  branch_tag1_in,      // which branch tag
    // pc_branch_in: PC of the branch being resolved (from scheduler pc_instr)
    input  wire [15:0] pc_branch_in,
    // ---- CDB2 : ALU2 result ----------------------------------
    input  wire [15:0] alu_out_2,
    input  wire [3:0]  instr_tag_2,
    input  wire        data_valid_2,
    // ---- CFB : flags from ALU1, ALU2, ALU3 ------------------
    input  wire [7:0]  cfb_flag1,
    input  wire [3:0]  cfb_tag1,
    input  wire        cfb_valid1,
    input  wire [7:0]  cfb_flag2,
    input  wire [3:0]  cfb_tag2,
    input  wire        cfb_valid2,
    input  wire [7:0]  cfb_flag3,
    input  wire [3:0]  cfb_tag3,
    input  wire        cfb_valid3,
    // ---- ALU3 : Load / Store address unit --------------------
    input  wire [15:0] alu3_out_in,      // effective address
    input  wire        store_in,          // 1 = store instruction
    input  wire [15:0] store_data_in,    // data to write to memory
    input  wire [3:0]  tag3_in,          // RR_tag from ALU3
    input  wire        alu3_valid,
    input  wire [15:0] dmem_read_data,   // load data from memory
    // ---- Misprediction ---------------------------------------
    input  wire        misprediction,
    input  wire [15:0] misprediction_pc,
    // ---- Commit to ARF (non-store, head & head+1) -----------
    output reg  [2:0]  AR_dest_1,
    output reg  [15:0] wb_data_1,
    output reg         commit_1,
    output reg  [2:0]  AR_dest_2,
    output reg  [15:0] wb_data_2,
    output reg         commit_2,
    // ---- Flag commit to FARF (head & head+1) ----------------
    // Fired on every commit (store or non-store) so that FARF
    // always reflects the in-order committed flag state.
    // flag_out    : t_ren_flag  (flag value updated by CFB)
    // flag_tag_out: t_flag_tag  (rename tag, for FARF addressing)
    // flag_commit : '1' for one cycle when this slot commits
    output reg  [7:0]  flag_out_1,
    output reg  [3:0]  flag_tag_out_1,
    output reg         flag_commit_1,
    output reg  [7:0]  flag_out_2,
    output reg  [3:0]  flag_tag_out_2,
    output reg         flag_commit_2,
    // ---- Commit to Store Buffer (store, head & head+1) ------
    output reg  [15:0] store_addr_out_1,
    output reg  [15:0] store_data_out_1,
    output reg         store_valid_1,
    output reg  [15:0] store_addr_out_2,
    output reg  [15:0] store_data_out_2,
    output reg         store_valid_2,
    // ---- Flush notification (to RS, fetch, rename) ----------
    output wire        flush_out,
    output wire [3:0]  flush_tail_out
);

    localparam DEPTH = 16;

    // ----------------------------------------------------------------
    // 1-bit per entry
    // ----------------------------------------------------------------
    reg        t_busy     [0:DEPTH-1];
    reg        t_wb_valid [0:DEPTH-1];
    reg        t_spec     [0:DEPTH-1];
    reg        t_branch   [0:DEPTH-1];
    reg        t_store    [0:DEPTH-1];
    reg        t_ready    [0:DEPTH-1];
    // ----------------------------------------------------------------
    // Multi-bit per entry
    // ----------------------------------------------------------------
    reg [15:0] t_ip            [0:DEPTH-1];
    reg [15:0] t_wb_data       [0:DEPTH-1];
    reg [15:0] t_store_addr    [0:DEPTH-1];
    // PC of the branch this entry is speculative under (for precise spec-clear)
    reg [15:0] t_spec_branch_pc[0:DEPTH-1];
    reg [3:0]  t_rr_tag        [0:DEPTH-1];
    reg [2:0]  t_ar_dest       [0:DEPTH-1];
    reg [2:0]  t_tag_branch    [0:DEPTH-1];
    reg [7:0]  t_flag_reg      [0:DEPTH-1];
    reg [3:0]  t_flag_tag      [0:DEPTH-1];
    reg [7:0]  t_ren_flag      [0:DEPTH-1];
    // ----------------------------------------------------------------
    // FIFO pointers (4-bit, wraps mod 16 naturally)
    // ----------------------------------------------------------------
    reg [3:0]  head = 4'b0;
    reg [3:0]  tail = 4'b0;
    // ----------------------------------------------------------------
    // Flush registered outputs (avoid combinational glitches)
    // ----------------------------------------------------------------
    reg        t_flush      = 1'b0;
    reg [3:0]  t_flush_tail = 4'b0;

    assign flush_out      = t_flush;
    assign flush_tail_out = t_flush_tail;

    // ==============================================================
    // Main clocked process
    //
    // Steps per rising edge:
    //   1. Dispatch     - write new entries; t_spec set from speculation input
    //   2. CDB1 update  - wb_data from ALU1; correct-branch clears spec by PC
    //   3. CDB2 update  - wb_data from ALU2
    //   4. CFB update   - ren_flag from all three flag channels
    //   5. ALU3 update  - store_addr / wb_data from load-store unit
    //   6. Ready update - set ready when wb_valid=1 and spec=0
    //   7. Misprediction flush - clear entries after bad branch
    //   8. Commit       - advance head by 0, 1, or 2
    // ==============================================================
    integer i;
    always @(posedge clk) begin : rob_proc
        integer v_w1, v_w2, v_h1, v_h2, v_adv;
        reg [3:0] v_branch_ptr, v_bp1, v_new_tail, v_dist_entry, v_dist_tail;
        reg       v_branch_found;

        if (rst) begin
            for (i = 0; i < DEPTH; i = i + 1) begin
                t_busy[i]          <= 1'b0;
                t_wb_valid[i]      <= 1'b0;
                t_spec[i]          <= 1'b0;
                t_branch[i]        <= 1'b0;
                t_store[i]         <= 1'b0;
                t_ready[i]         <= 1'b0;
                t_ip[i]            <= 16'b0;
                t_wb_data[i]       <= 16'b0;
                t_store_addr[i]    <= 16'b0;
                t_spec_branch_pc[i]<= 16'b0;
                t_rr_tag[i]        <= 4'b0;
                t_ar_dest[i]       <= 3'b0;
                t_tag_branch[i]    <= 3'b0;
                t_flag_reg[i]      <= 8'b0;
                t_flag_tag[i]      <= 4'b0;
                t_ren_flag[i]      <= 8'b0;
            end
            head         <= 4'b0;
            tail         <= 4'b0;
            t_flush      <= 1'b0;
            t_flush_tail <= 4'b0;
        end else begin
            t_flush <= 1'b0;
            // ==================================================
            // 1. DISPATCH
            //
            // t_spec is set from the branch predictor's speculation
            // signal (not from dispatch.vhd outputs any more).
            //   speculation='1'  -> this instruction is behind an
            //                       in-flight predicted-taken branch.
            //   speculation='0'  -> no unresolved branch; not spec.
            //
            // t_spec_branch_pc records which branch PC this entry
            // is waiting on, so spec can be cleared precisely when
            // that branch resolves correctly (step 2).
            // ==================================================
            if (busy1_rob) begin
                v_w1 = waddr1_rob_disp;
                t_busy          [v_w1] <= 1'b1;
                t_ip            [v_w1] <= pc1_rob;
                t_ar_dest       [v_w1] <= rd1_rob;
                t_rr_tag        [v_w1] <= rd1_tag_rob;
                t_flag_reg      [v_w1] <= flag1_rob;
                t_flag_tag      [v_w1] <= flag1_tag_rob;
                t_ren_flag      [v_w1] <= flag1_rob;   // init: will be updated by CFB
                t_wb_data       [v_w1] <= 16'b0;
                t_wb_valid      [v_w1] <= 1'b0;
                t_ready         [v_w1] <= 1'b0;
                t_branch        [v_w1] <= 1'b0;
                t_store         [v_w1] <= 1'b0;
                t_tag_branch    [v_w1] <= branch_tag1_in; // latch current branch tag
                t_store_addr    [v_w1] <= 16'b0;
                // BUG 12 FIX: spec comes from branch predictor, not dispatch
                t_spec          [v_w1] <= speculation;
                t_spec_branch_pc[v_w1] <= speculation_pc;
                tail <= waddr1_rob_disp + 4'd1;
            end
            if (busy2_rob) begin
                v_w2 = waddr2_rob_disp;
                t_busy          [v_w2] <= 1'b1;
                t_ip            [v_w2] <= pc2_rob;
                t_ar_dest       [v_w2] <= rd2_rob;
                t_rr_tag        [v_w2] <= rd2_tag_rob;
                t_flag_reg      [v_w2] <= flag2_rob;
                t_flag_tag      [v_w2] <= flag2_tag_rob;
                t_ren_flag      [v_w2] <= flag2_rob;
                t_wb_data       [v_w2] <= 16'b0;
                t_wb_valid      [v_w2] <= 1'b0;
                t_ready         [v_w2] <= 1'b0;
                t_branch        [v_w2] <= 1'b0;
                t_store         [v_w2] <= 1'b0;
                t_tag_branch    [v_w2] <= branch_tag1_in;
                t_store_addr    [v_w2] <= 16'b0;
                // BUG 12 FIX: spec comes from branch predictor
                t_spec          [v_w2] <= speculation;
                t_spec_branch_pc[v_w2] <= speculation_pc;
                tail <= waddr2_rob_disp + 4'd1;
            end
            // ==================================================
            // 2. CDB1 UPDATE  (ALU1 result + branch resolution)
            //
            // Writeback: tag-match on t_rr_tag.
            //
            // Correct branch (branch1_in=1, misprediction=0):
            //   Clear t_spec on every entry whose t_spec_branch_pc
            //   equals pc_branch_in (the PC of the executing branch,
            //   forwarded from the scheduler's pc_instr output).
            //   This is precise: only entries speculative under
            //   THIS branch are cleared; any later branch's shadow
            //   entries are left speculative.
            //
            // Misprediction (branch1_in=1, misprediction=1):
            //   Mark t_branch on the branch entry; flush in step 7.
            // ==================================================
            if (data_valid_1) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_rr_tag[i] == instr_tag_1) begin
                        t_wb_data [i] <= alu_out_1;
                        t_wb_valid[i] <= 1'b1;
                        if (branch1_in) begin
                            t_branch    [i] <= misprediction;
                            t_tag_branch[i] <= branch_tag1_in;
                        end
                    end
                end
                // Correct prediction: clear spec for entries waiting
                // on the branch that just resolved at pc_branch_in.
                if (branch1_in && !misprediction) begin
                    for (i = 0; i < DEPTH; i = i + 1) begin
                        if (t_busy[i] && t_spec[i] &&
                            t_spec_branch_pc[i] == pc_branch_in) begin
                            t_spec[i] <= 1'b0;
                        end
                    end
                end
            end
            // ==================================================
            // 3. CDB2 UPDATE  (ALU2 result, arithmetic only)
            // ==================================================
            if (data_valid_2) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_rr_tag[i] == instr_tag_2) begin
                        t_wb_data [i] <= alu_out_2;
                        t_wb_valid[i] <= 1'b1;
                    end
                end
            end
            // ==================================================
            // 4. CFB UPDATE  (rename_flag_reg, all 3 channels)
            //    Matched on t_flag_tag; writes full 8-bit result
            //    into t_ren_flag.  This is the value that will be
            //    committed to FARF at the head.
            // ==================================================
            if (cfb_valid1) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_flag_tag[i] == cfb_tag1) begin
                        t_ren_flag[i] <= cfb_flag1;
                    end
                end
            end
            if (cfb_valid2) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_flag_tag[i] == cfb_tag2) begin
                        t_ren_flag[i] <= cfb_flag2;
                    end
                end
            end
            if (cfb_valid3) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_flag_tag[i] == cfb_tag3) begin
                        t_ren_flag[i] <= cfb_flag3;
                    end
                end
            end
            // ==================================================
            // 5. ALU3 UPDATE  (Load / Store address unit)
            //
            //   store_in=1 (SW/SM/SMF):
            //     t_store_addr <- alu3_out_in   (effective address)
            //     t_wb_data    <- store_data_in  (data to write)
            //     t_store      <- 1
            //
            //   store_in=0 (LW/LM/LMF):
            //     t_wb_data <- alu3_out_in (load address -> mem)
            //     t_store stays 0
            //
            //   t_wb_valid set in both cases.
            // ==================================================
            if (alu3_valid) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_rr_tag[i] == tag3_in) begin
                        if (store_in) begin
                            t_store     [i] <= 1'b1;
                            t_store_addr[i] <= alu3_out_in;
                            t_wb_data   [i] <= store_data_in;
                        end else begin
                            t_wb_data[i] <= dmem_read_data;
                        end
                        t_wb_valid[i] <= 1'b1;
                    end
                end
            end
            // ==================================================
            // 6. READY UPDATE
            //    Entry is commit-ready when:
            //      (a) result has arrived  (t_wb_valid = 1)
            //      (b) not speculative      (t_spec = 0)
            //    Signal writes from steps 2-5 are NOT visible
            //    here in the same cycle. Ready lags one cycle.
            // ==================================================
            for (i = 0; i < DEPTH; i = i + 1) begin
                if (t_busy[i] && t_wb_valid[i] && !t_spec[i]) begin
                    t_ready[i] <= 1'b1;
                end
            end
            // ==================================================
            // 7. MISPREDICTION FLUSH
            //
            //    Step A: find the branch entry by misprediction_pc.
            //    Step B: flush all entries YOUNGER than the branch
            //            (circular FIFO order, branch_ptr+1 to tail-1).
            //
            //    Circular distance check (4-bit unsigned, mod 16):
            //      dist(i)    = (i    - (branch_ptr+1)) mod 16
            //      dist(tail) = (tail - (branch_ptr+1)) mod 16
            //      Flush if dist(i) < dist(tail).
            //
            //    The branch entry itself is kept (already executed).
            //    Tail resets to branch_ptr+1.
            // ==================================================
            if (misprediction) begin
                v_branch_found = 1'b0;
                v_branch_ptr   = 4'b0;
                v_new_tail     = 4'b0;
                // Step A: find branch entry by PC
                for (i = 0; i < DEPTH; i = i + 1) begin
                    if (t_busy[i] && t_ip[i] == misprediction_pc && !v_branch_found) begin
                        v_branch_found = 1'b1;
                        v_branch_ptr   = i[3:0];
                        v_new_tail     = i[3:0] + 4'd1;
                    end
                end
                // Step B: flush younger entries via circular distance
                if (v_branch_found) begin
                    v_bp1 = v_branch_ptr + 4'd1;
                    for (i = 0; i < DEPTH; i = i + 1) begin
                        v_dist_entry = i[3:0] - v_bp1;
                        v_dist_tail  = tail - v_bp1;
                        if (v_dist_entry < v_dist_tail) begin
                            t_busy          [i] <= 1'b0;
                            t_ready         [i] <= 1'b0;
                            t_wb_valid      [i] <= 1'b0;
                            t_spec          [i] <= 1'b0;
                            t_branch        [i] <= 1'b0;
                            t_store         [i] <= 1'b0;
                            t_wb_data       [i] <= 16'b0;
                            t_store_addr    [i] <= 16'b0;
                            t_spec_branch_pc[i] <= 16'b0;
                        end
                    end
                    tail         <= v_new_tail;
                    t_flush      <= 1'b1;
                    t_flush_tail <= v_new_tail;
                end
            end
            // ==================================================
            // 8. COMMIT  (head and head+1, strictly in order)
            //
            //    Head commits if: busy=1 and ready=1.
            //    Head+1 commits only if head also commits.
            //    Committed entries cleared (busy=0, ready=0).
            //    Head pointer advances by 0, 1, or 2.
            //
            //    t_ready here reflects the PREVIOUS cycle.
            //    The combinational commit_out process drives
            //    output ports immediately when t_ready goes high,
            //    so downstream samples data one cycle before the
            //    ROB clears the entry.
            // ==================================================
            v_h1  = head;
            v_h2  = head + 4'd1;
            v_adv = 0;
            if (t_busy[v_h1] && t_ready[v_h1]) begin
                t_busy    [v_h1] <= 1'b0;
                t_ready   [v_h1] <= 1'b0;
                t_wb_valid[v_h1] <= 1'b0;
                v_adv = 1;
                if (t_busy[v_h2] && t_ready[v_h2]) begin
                    t_busy    [v_h2] <= 1'b0;
                    t_ready   [v_h2] <= 1'b0;
                    t_wb_valid[v_h2] <= 1'b0;
                    v_adv = 2;
                end
            end
            head <= head + v_adv;
        end  // rst
    end  // rising_edge

    // ==============================================================
    // Combinational commit output
    //
    // Reads head / head+1 and drives output ports directly from
    // t_ready (which reflects the previous cycle's state).
    //
    // Integer result:
    //   Non-store -> commit_N = 1, store_valid_N = 0  (write ARF)
    //   Store     -> commit_N = 0, store_valid_N = 1  (write SB)
    //
    // Flag result (NEW):
    //   flag_commit_N = 1 on EVERY commit (store or non-store).
    //   flag_out_N    = t_ren_flag(head_N)  -- CFB-updated flag value
    //   flag_tag_out_N= t_flag_tag(head_N)  -- rename tag, for FARF
    //   FARF uses these to write back the committed in-order flag state.
    // ==============================================================
    always @(head, t_busy[0], t_busy[1], t_busy[2], t_busy[3],
             t_busy[4], t_busy[5], t_busy[6], t_busy[7],
             t_busy[8], t_busy[9], t_busy[10], t_busy[11],
             t_busy[12], t_busy[13], t_busy[14], t_busy[15],
             t_ready[0], t_ready[1], t_ready[2], t_ready[3],
             t_ready[4], t_ready[5], t_ready[6], t_ready[7],
             t_ready[8], t_ready[9], t_ready[10], t_ready[11],
             t_ready[12], t_ready[13], t_ready[14], t_ready[15],
             t_store[0], t_store[1], t_store[2], t_store[3],
             t_store[4], t_store[5], t_store[6], t_store[7],
             t_store[8], t_store[9], t_store[10], t_store[11],
             t_store[12], t_store[13], t_store[14], t_store[15],
             t_ar_dest[0], t_ar_dest[1], t_ar_dest[2], t_ar_dest[3],
             t_ar_dest[4], t_ar_dest[5], t_ar_dest[6], t_ar_dest[7],
             t_ar_dest[8], t_ar_dest[9], t_ar_dest[10], t_ar_dest[11],
             t_ar_dest[12], t_ar_dest[13], t_ar_dest[14], t_ar_dest[15],
             t_wb_data[0], t_wb_data[1], t_wb_data[2], t_wb_data[3],
             t_wb_data[4], t_wb_data[5], t_wb_data[6], t_wb_data[7],
             t_wb_data[8], t_wb_data[9], t_wb_data[10], t_wb_data[11],
             t_wb_data[12], t_wb_data[13], t_wb_data[14], t_wb_data[15],
             t_store_addr[0], t_store_addr[1], t_store_addr[2], t_store_addr[3],
             t_store_addr[4], t_store_addr[5], t_store_addr[6], t_store_addr[7],
             t_store_addr[8], t_store_addr[9], t_store_addr[10], t_store_addr[11],
             t_store_addr[12], t_store_addr[13], t_store_addr[14], t_store_addr[15],
             t_ren_flag[0], t_ren_flag[1], t_ren_flag[2], t_ren_flag[3],
             t_ren_flag[4], t_ren_flag[5], t_ren_flag[6], t_ren_flag[7],
             t_ren_flag[8], t_ren_flag[9], t_ren_flag[10], t_ren_flag[11],
             t_ren_flag[12], t_ren_flag[13], t_ren_flag[14], t_ren_flag[15],
             t_flag_tag[0], t_flag_tag[1], t_flag_tag[2], t_flag_tag[3],
             t_flag_tag[4], t_flag_tag[5], t_flag_tag[6], t_flag_tag[7],
             t_flag_tag[8], t_flag_tag[9], t_flag_tag[10], t_flag_tag[11],
             t_flag_tag[12], t_flag_tag[13], t_flag_tag[14], t_flag_tag[15]) begin : commit_out
        integer v_h1, v_h2;
        v_h1 = head;
        v_h2 = head + 4'd1;
        // ---- Defaults ----
        AR_dest_1        = 3'b0;
        wb_data_1        = 16'b0;
        commit_1         = 1'b0;
        store_addr_out_1 = 16'b0;
        store_data_out_1 = 16'b0;
        store_valid_1    = 1'b0;
        flag_out_1       = 8'b0;
        flag_tag_out_1   = 4'b0;
        flag_commit_1    = 1'b0;
        AR_dest_2        = 3'b0;
        wb_data_2        = 16'b0;
        commit_2         = 1'b0;
        store_addr_out_2 = 16'b0;
        store_data_out_2 = 16'b0;
        store_valid_2    = 1'b0;
        flag_out_2       = 8'b0;
        flag_tag_out_2   = 4'b0;
        flag_commit_2    = 1'b0;
        // ---- Slot 1 : head ----
        if (t_busy[v_h1] && t_ready[v_h1]) begin
            // Integer / data result
            AR_dest_1 = t_ar_dest[v_h1];
            wb_data_1 = t_wb_data[v_h1];
            if (!t_store[v_h1]) begin
                commit_1 = 1'b1;                         // ARF writeback
            end else begin
                store_addr_out_1 = t_store_addr[v_h1];
                store_data_out_1 = t_wb_data   [v_h1];
                store_valid_1    = 1'b1;                 // store buffer
            end
            // Flag writeback (always, store or non-store)
            flag_out_1     = t_ren_flag[v_h1];
            flag_tag_out_1 = t_flag_tag[v_h1];
            flag_commit_1  = 1'b1;
            // ---- Slot 2 : head+1 (only if head also commits) ----
            if (t_busy[v_h2] && t_ready[v_h2]) begin
                AR_dest_2 = t_ar_dest[v_h2];
                wb_data_2 = t_wb_data[v_h2];
                if (!t_store[v_h2]) begin
                    commit_2 = 1'b1;
                end else begin
                    store_addr_out_2 = t_store_addr[v_h2];
                    store_data_out_2 = t_wb_data   [v_h2];
                    store_valid_2    = 1'b1;
                end
                flag_out_2     = t_ren_flag[v_h2];
                flag_tag_out_2 = t_flag_tag[v_h2];
                flag_commit_2  = 1'b1;
            end
        end
    end

endmodule




*/



module rob (
    input  wire        clk,
    input  wire        rst,

    //Dispatch from RS
    input  wire        busy1_rob,
    input  wire [15:0] pc1_rob,
    input  wire [2:0]  rd1_rob,            // AR_dest
    input  wire [3:0]  rd1_tag_rob,
    input  wire [7:0]  flag1_rob,          // flag_reg at dispatch
    input  wire [3:0]  flag1_tag_rob,
    input  wire [3:0]  waddr1_rob_disp,

    input  wire        busy2_rob,
    input  wire [15:0] pc2_rob,
    input  wire [2:0]  rd2_rob,
    input  wire [3:0]  rd2_tag_rob,
    input  wire [7:0]  flag2_rob,
    input  wire [3:0]  flag2_tag_rob,
    input  wire [3:0]  waddr2_rob_disp,

    //Branch Predictor
    input  wire        speculation,
    input  wire [15:0] speculation_pc,

    //CDB1
    input  wire [15:0] alu_out_1,
    input  wire [3:0]  instr_tag_1,
    input  wire        data_valid_1,
    input  wire        branch1_in,          // ALU1 resolved a branch
    input  wire [2:0]  branch_tag1_in,      // which branch tag
    // pc_branch_in: PC of the branch being resolved (from scheduler pc_instr)
    input  wire [15:0] pc_branch_in,

    //CDB2
    input  wire [15:0] alu_out_2,
    input  wire [3:0]  instr_tag_2,
    input  wire        data_valid_2,

    // CFB
    input  wire [7:0]  cfb_flag1,
    input  wire [3:0]  cfb_tag1,
    input  wire        cfb_valid1,
    input  wire [7:0]  cfb_flag2,
    input  wire [3:0]  cfb_tag2,
    input  wire        cfb_valid2,
    input  wire [7:0]  cfb_flag3,
    input  wire [3:0]  cfb_tag3,
    input  wire        cfb_valid3,

    // from ALU3
    input  wire [15:0] alu3_out_in,        // effective address
    input  wire        store_in,            // 1 = store instruction
    input  wire [15:0] store_data_in,       // data to write to memory
    input  wire [3:0]  tag3_in,             // RR_tag from ALU3
    input  wire        alu3_valid,
    input  wire [15:0] dmem_read_data,      // load data from memory

    // Misprediction
    input  wire        misprediction,
    input  wire [15:0] misprediction_pc,

    // Commit to ARF
    output reg  [2:0]  AR_dest_1,
    output reg  [15:0] wb_data_1,
    output reg         commit_1,

    output reg  [2:0]  AR_dest_2,
    output reg  [15:0] wb_data_2,
    output reg         commit_2,

    // Flag commit to FARF
    output reg  [7:0]  flag_out_1,
    output reg  [3:0]  flag_tag_out_1,
    output reg         flag_commit_1,

    output reg  [7:0]  flag_out_2,
    output reg  [3:0]  flag_tag_out_2,
    output reg         flag_commit_2,

    // Commit to Store Buffer
    output reg  [15:0] store_addr_out_1,
    output reg  [15:0] store_data_out_1,
    output reg         store_valid_1,

    output reg  [15:0] store_addr_out_2,
    output reg  [15:0] store_data_out_2,
    output reg         store_valid_2,

    // Flush notification
    output wire        flush_out,
    output wire [3:0]  flush_tail_out,
    // Stall: asserted when ROB is full (all 16 slots busy)
output wire stall
);

    // -------------------------------------------------------------------------
    // Internal state: one bit per ROB slot (packed vectors, indexed [0..15])
    // -------------------------------------------------------------------------
    reg [15:0] t_busy;
    reg [15:0] t_wb_valid;
    reg [15:0] t_spec;
    reg [15:0] t_branch;
    reg [15:0] t_store;
    reg [15:0] t_ready;

    // Per-slot data arrays                               -- All slots of ROB
    reg [15:0] t_ip             [0:15];
    reg [15:0] t_wb_data        [0:15];
    reg [15:0] t_store_addr     [0:15];
    reg [15:0] t_spec_branch_pc [0:15];
    reg [3:0]  t_rr_tag         [0:15];
    reg [2:0]  t_ar_dest        [0:15];
    reg [2:0]  t_tag_branch     [0:15];
    reg [7:0]  t_flag_reg       [0:15];
    reg [3:0]  t_flag_tag       [0:15];
    reg [7:0]  t_ren_flag       [0:15];

    reg [3:0]  head;
    reg [3:0]  tail;

    reg        t_flush;
    reg [3:0]  t_flush_tail;

    // -------------------------------------------------------------------------
    // Variables for the sequential process
    // (equivalent to VHDL process variables; updated with blocking assignments)
    // -------------------------------------------------------------------------
    integer    i;
    integer    a_w1, a_w2;
    integer    a_h1, a_h2;
    reg [1:0]  go;              // Advance signal
    reg [3:0]  a_branch_ptr;
    reg [3:0]  a_bp1;
    reg        a_branch_found;
    reg [3:0]  a_new_tail;
    reg [3:0]  a_dist_entry;
    reg [3:0]  a_dist_tail;


// ROB is full when every slot is busy; stall upstream dispatch
assign stall = &t_busy;
    // =========================================================================
    // Sequential process
    // =========================================================================
    always @(posedge clk) begin
        if (rst) begin
            t_busy          <= 16'b0;
            t_wb_valid      <= 16'b0;
            t_spec          <= 16'b0;
            t_branch        <= 16'b0;
            t_store         <= 16'b0;
            t_ready         <= 16'b0;
            for (i = 0; i < 16; i = i + 1) begin
                t_ip[i]             <= 16'b0;
                t_wb_data[i]        <= 16'b0;
                t_store_addr[i]     <= 16'b0;
                t_spec_branch_pc[i] <= 16'b0;
                t_rr_tag[i]         <= 4'b0;
                t_ar_dest[i]        <= 3'b0;
                t_tag_branch[i]     <= 3'b0;
                t_flag_reg[i]       <= 8'b0;
                t_flag_tag[i]       <= 4'b0;
                t_ren_flag[i]       <= 8'b0;
            end
            head            <= 4'b0;
            tail            <= 4'b0;
            t_flush         <= 1'b0;
            t_flush_tail    <= 4'b0;

        end else begin

            t_flush <= 1'b0;

            if (busy1_rob) begin                          //set busy so that that line is considered to be used
                a_w1 = waddr1_rob_disp;
                t_busy[a_w1]           <= 1'b1;
                t_ip[a_w1]             <= pc1_rob;
                t_ar_dest[a_w1]        <= rd1_rob;
                t_rr_tag[a_w1]         <= rd1_tag_rob;

                t_flag_reg[a_w1]       <= flag1_rob;
                t_flag_tag[a_w1]       <= flag1_tag_rob;

                t_ren_flag[a_w1]       <= flag1_rob;
                t_wb_data[a_w1]        <= 16'b0;
                t_wb_valid[a_w1]       <= 1'b0;
                t_ready[a_w1]          <= 1'b0;
                t_branch[a_w1]         <= 1'b0;
                t_store[a_w1]          <= 1'b0;
                t_tag_branch[a_w1]     <= branch_tag1_in;
                t_store_addr[a_w1]     <= 16'b0;

                t_spec[a_w1]           <= speculation;
                t_spec_branch_pc[a_w1] <= speculation_pc;
                tail                   <= waddr1_rob_disp + 4'd1;
            end

            if (busy2_rob) begin                            //set busy so that that line is considered to be used
                a_w2 = waddr2_rob_disp;
                t_busy[a_w2]           <= 1'b1;
                t_ip[a_w2]             <= pc2_rob;
                t_ar_dest[a_w2]        <= rd2_rob;
                t_rr_tag[a_w2]         <= rd2_tag_rob;
                t_flag_reg[a_w2]       <= flag2_rob;
                t_flag_tag[a_w2]       <= flag2_tag_rob;
                t_ren_flag[a_w2]       <= flag2_rob;
                t_wb_data[a_w2]        <= 16'b0;
                t_wb_valid[a_w2]       <= 1'b0;
                t_ready[a_w2]          <= 1'b0;
                t_branch[a_w2]         <= 1'b0;
                t_store[a_w2]          <= 1'b0;
                t_tag_branch[a_w2]     <= branch_tag1_in;
                t_store_addr[a_w2]     <= 16'b0;
                t_spec[a_w2]           <= speculation;
                t_spec_branch_pc[a_w2] <= speculation_pc;
                tail                   <= waddr2_rob_disp + 4'd1;
            end

            // CDB1 UPDATE
            if (data_valid_1) begin
                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_rr_tag[i] == instr_tag_1) begin
                        t_wb_data[i]  <= alu_out_1;
                        t_wb_valid[i] <= 1'b1;
                        if (branch1_in) begin
                            t_branch[i]     <= misprediction;
                            t_tag_branch[i] <= branch_tag1_in;
                        end
                    end
                end

                if (branch1_in && !misprediction) begin
                    for (i = 0; i < 16; i = i + 1) begin
                        if (t_busy[i] && t_spec[i] &&
                            t_spec_branch_pc[i] == pc_branch_in) begin
                            t_spec[i] <= 1'b0;
                        end
                    end
                end
            end

            // CDB2 UPDATE
            if (data_valid_2) begin
                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_rr_tag[i] == instr_tag_2) begin
                        t_wb_data[i]  <= alu_out_2;
                        t_wb_valid[i] <= 1'b1;
                    end
                end
            end

            // CFB UPDATE
            if (cfb_valid1) begin
                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_flag_tag[i] == cfb_tag1) begin
                        t_ren_flag[i] <= cfb_flag1;
                    end
                end
            end

            if (cfb_valid2) begin
                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_flag_tag[i] == cfb_tag2) begin
                        t_ren_flag[i] <= cfb_flag2;
                    end
                end
            end

            if (cfb_valid3) begin
                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_flag_tag[i] == cfb_tag3) begin
                        t_ren_flag[i] <= cfb_flag3;
                    end
                end
            end

            // ALU3 UPDATE
            if (alu3_valid) begin
                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_rr_tag[i] == tag3_in) begin
                        if (store_in) begin
                            t_store[i]      <= 1'b1;
                            t_store_addr[i] <= alu3_out_in;
                            t_wb_data[i]    <= store_data_in;
                        end else begin
                            t_wb_data[i]    <= dmem_read_data;
                        end
                        t_wb_valid[i] <= 1'b1;
                    end
                end
            end

            // READY UPDATE
            for (i = 0; i < 16; i = i + 1) begin
                if (t_busy[i] && t_wb_valid[i] && !t_spec[i]) begin
                    t_ready[i] <= 1'b1;
                end
            end

            // MISPREDICTION
            if (misprediction) begin
                a_branch_found = 1'b0;
                a_branch_ptr   = 4'b0;
                a_new_tail     = 4'b0;

                for (i = 0; i < 16; i = i + 1) begin
                    if (t_busy[i] && t_ip[i] == misprediction_pc
                        && !a_branch_found) begin
                        a_branch_found = 1'b1;
                        a_branch_ptr   = i[3:0];
                        a_new_tail     = i[3:0] + 4'd1;
                    end
                end

                if (a_branch_found) begin                //To check if branch came
                    a_bp1 = a_branch_ptr + 4'd1;

                    for (i = 0; i < 16; i = i + 1) begin
                        a_dist_entry = i[3:0] - a_bp1;
                        a_dist_tail  = tail   - a_bp1;
                        if (a_dist_entry < a_dist_tail) begin
                            t_busy[i]           <= 1'b0;
                            t_ready[i]          <= 1'b0;
                            t_wb_valid[i]       <= 1'b0;
                            t_spec[i]           <= 1'b0;
                            t_branch[i]         <= 1'b0;
                            t_store[i]          <= 1'b0;
                            t_wb_data[i]        <= 16'b0;
                            t_store_addr[i]     <= 16'b0;
                            t_spec_branch_pc[i] <= 16'b0;
                        end
                    end

                    tail         <= a_new_tail;
                    t_flush      <= 1'b1;
                    t_flush_tail <= a_new_tail;
                end
            end

            // COMMIT
            a_h1 = head;
            a_h2 = head + 4'd1;     // 4-bit add: wraps 15->0 matching VHDL unsigned behaviour
            go   = 2'd0;            // Advance signal

            if (t_busy[a_h1] && t_ready[a_h1]) begin
                t_busy[a_h1]     <= 1'b0;
                t_ready[a_h1]    <= 1'b0;
                t_wb_valid[a_h1] <= 1'b0;
                go = 2'd1;

                if (t_busy[a_h2] && t_ready[a_h2]) begin
                    t_busy[a_h2]     <= 1'b0;
                    t_ready[a_h2]    <= 1'b0;
                    t_wb_valid[a_h2] <= 1'b0;
                    go = 2'd2;
                end
            end

            head <= head + go;

        end
    end


    // =========================================================================
    //To send all the signals out during commit
    // =========================================================================
    always @(head, t_busy, t_ready, t_store,
             t_ar_dest, t_wb_data, t_store_addr,
             t_ren_flag, t_flag_tag) begin

        // h1/h2 computed locally; 4-bit add preserves VHDL unsigned wrap
        // (head is reg [3:0] so head+4'd1 is a 4-bit expression)

        AR_dest_1        = 3'b0;
        wb_data_1        = 16'b0;
        commit_1         = 1'b0;
        store_addr_out_1 = 16'b0;
        store_data_out_1 = 16'b0;
        store_valid_1    = 1'b0;
        flag_out_1       = 8'b0;
        flag_tag_out_1   = 4'b0;
        flag_commit_1    = 1'b0;

        AR_dest_2        = 3'b0;
        wb_data_2        = 16'b0;
        commit_2         = 1'b0;
        store_addr_out_2 = 16'b0;
        store_data_out_2 = 16'b0;
        store_valid_2    = 1'b0;
        flag_out_2       = 8'b0;
        flag_tag_out_2   = 4'b0;
        flag_commit_2    = 1'b0;

        if (t_busy[head] && t_ready[head]) begin

            AR_dest_1 = t_ar_dest[head];
            wb_data_1 = t_wb_data[head];
            if (!t_store[head]) begin
                commit_1 = 1'b1;
            end else begin
                store_addr_out_1 = t_store_addr[head];
                store_data_out_1 = t_wb_data[head];
                store_valid_1    = 1'b1;
            end

            flag_out_1     = t_ren_flag[head];
            flag_tag_out_1 = t_flag_tag[head];
            flag_commit_1  = 1'b1;

            if (t_busy[head + 4'd1] && t_ready[head + 4'd1]) begin

                AR_dest_2 = t_ar_dest[head + 4'd1];
                wb_data_2 = t_wb_data[head + 4'd1];
                if (!t_store[head + 4'd1]) begin
                    commit_2 = 1'b1;
                end else begin
                    store_addr_out_2 = t_store_addr[head + 4'd1];
                    store_data_out_2 = t_wb_data[head + 4'd1];
                    store_valid_2    = 1'b1;
                end

                flag_out_2     = t_ren_flag[head + 4'd1];
                flag_tag_out_2 = t_flag_tag[head + 4'd1];
                flag_commit_2  = 1'b1;

            end
        end
    end

    assign flush_out      = t_flush;
    assign flush_tail_out = t_flush_tail;

endmodule