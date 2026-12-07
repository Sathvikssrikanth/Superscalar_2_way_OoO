library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rob is
    port (
        clk : in std_logic;
        rst : in std_logic;

        --Dispatch from RS
        busy1_rob       : in  std_logic;
        pc1_rob         : in  std_logic_vector(15 downto 0);
        rd1_rob         : in  std_logic_vector(2  downto 0);   -- AR_dest
        rd1_tag_rob     : in  std_logic_vector(3  downto 0);
        flag1_rob       : in  std_logic_vector(7  downto 0);   -- flag_reg at dispatch
        flag1_tag_rob   : in  std_logic_vector(3  downto 0);
        waddr1_rob_disp : in  std_logic_vector(3  downto 0);

        busy2_rob       : in  std_logic;
        pc2_rob         : in  std_logic_vector(15 downto 0);
        rd2_rob         : in  std_logic_vector(2  downto 0);
        rd2_tag_rob     : in  std_logic_vector(3  downto 0);
        flag2_rob       : in  std_logic_vector(7  downto 0);
        flag2_tag_rob   : in  std_logic_vector(3  downto 0);
        waddr2_rob_disp : in  std_logic_vector(3  downto 0);

        --Branch Predictor
        speculation     : in  std_logic;
        speculation_pc  : in  std_logic_vector(15 downto 0);

        --CDB1
        alu_out_1       : in  std_logic_vector(15 downto 0);
        instr_tag_1     : in  std_logic_vector(3  downto 0);
        data_valid_1    : in  std_logic;
        branch1_in      : in  std_logic;                      -- ALU1 resolved a branch
        branch_tag1_in  : in  std_logic_vector(2  downto 0);  -- which branch tag
        -- pc_branch_in: PC of the branch being resolved (from scheduler pc_instr)
        pc_branch_in    : in  std_logic_vector(15 downto 0);

        --CDB2
        alu_out_2       : in  std_logic_vector(15 downto 0);
        instr_tag_2     : in  std_logic_vector(3  downto 0);
        data_valid_2    : in  std_logic;

        -- CFB
        cfb_flag1       : in  std_logic_vector(7  downto 0);
        cfb_tag1        : in  std_logic_vector(3  downto 0);
        cfb_valid1      : in  std_logic;
        cfb_flag2       : in  std_logic_vector(7  downto 0);
        cfb_tag2        : in  std_logic_vector(3  downto 0);
        cfb_valid2      : in  std_logic;
        cfb_flag3       : in  std_logic_vector(7  downto 0);
        cfb_tag3        : in  std_logic_vector(3  downto 0);
        cfb_valid3      : in  std_logic;

        -- from ALU3
        alu3_out_in     : in  std_logic_vector(15 downto 0);  -- effective address
        store_in        : in  std_logic;                       -- 1 = store instruction
        store_data_in   : in  std_logic_vector(15 downto 0);  -- data to write to memory
        tag3_in         : in  std_logic_vector(3  downto 0);  -- RR_tag from ALU3
        alu3_valid      : in  std_logic;
        dmem_read_data  : in  std_logic_vector(15 downto 0);  -- load data from memory

        -- Misprediction
        misprediction    : in  std_logic;
        misprediction_pc : in  std_logic_vector(15 downto 0);

        -- Commit to ARF
        AR_dest_1        : out std_logic_vector(2  downto 0);
        wb_data_1        : out std_logic_vector(15 downto 0);
        commit_1         : out std_logic;

        AR_dest_2        : out std_logic_vector(2  downto 0);
        wb_data_2        : out std_logic_vector(15 downto 0);
        commit_2         : out std_logic;

        -- Flag commit to FARF
        flag_out_1       : out std_logic_vector(7  downto 0);
        flag_tag_out_1   : out std_logic_vector(3  downto 0);
        flag_commit_1    : out std_logic;

        flag_out_2       : out std_logic_vector(7  downto 0);
        flag_tag_out_2   : out std_logic_vector(3  downto 0);
        flag_commit_2    : out std_logic;

        -- Commit to Store Buffer
        store_addr_out_1 : out std_logic_vector(15 downto 0);
        store_data_out_1 : out std_logic_vector(15 downto 0);
        store_valid_1    : out std_logic;

        store_addr_out_2 : out std_logic_vector(15 downto 0);
        store_data_out_2 : out std_logic_vector(15 downto 0);
        store_valid_2    : out std_logic;

        -- Flush notification
        flush_out        : out std_logic;
        flush_tail_out   : out std_logic_vector(3  downto 0);

        -- Stall: asserted when ROB is full (all 16 slots busy)
        stall            : out std_logic
    );
end entity rob;

architecture rtl of rob is

    -- Internal state: one bit per ROB slot (packed vectors, indexed 0 to 15)
    signal t_busy     : std_logic_vector(0 to 15) := (others => '0');
    signal t_wb_valid : std_logic_vector(0 to 15) := (others => '0');
    signal t_spec     : std_logic_vector(0 to 15) := (others => '0');
    signal t_branch   : std_logic_vector(0 to 15) := (others => '0');
    signal t_store    : std_logic_vector(0 to 15) := (others => '0');
    signal t_ready    : std_logic_vector(0 to 15) := (others => '0');

    -- Per-slot data arrays, all slots of ROB
    type word_arr is array(0 to 15) of std_logic_vector(15 downto 0);
    type nibble_arr is array(0 to 15) of std_logic_vector(3  downto 0);
    type tri_arr is array(0 to 15) of std_logic_vector(2  downto 0);
    type byte_arr is array(0 to 15) of std_logic_vector(7  downto 0);

    signal t_ip        : word_arr   := (others => (others => '0'));
    signal t_wb_data   : word_arr   := (others => (others => '0'));
    signal t_store_addr  : word_arr   := (others => (others => '0'));
    signal t_spec_branch_pc : word_arr   := (others => (others => '0'));
    signal t_rr_tag     : nibble_arr := (others => (others => '0'));
    signal t_ar_dest    : tri_arr    := (others => (others => '0'));
    signal t_tag_branch : tri_arr    := (others => (others => '0'));
    signal t_flag_reg   : byte_arr   := (others => (others => '0'));
    signal t_flag_tag   : nibble_arr := (others => (others => '0'));
    signal t_ren_flag   : byte_arr   := (others => (others => '0'));

    signal head : unsigned(3 downto 0) := (others => '0');
    signal tail : unsigned(3 downto 0) := (others => '0');

    signal t_flush      : std_logic                    := '0';
    signal t_flush_tail : std_logic_vector(3 downto 0) := (others => '0');

begin

    -- ROB is full when every slot is busy; stall upstream dispatch
    stall <= and t_busy;

    -- Sequential process
    process(clk)
        -- Variables for the sequential process
        variable a_w1          : integer range 0 to 15;
        variable a_w2          : integer range 0 to 15;
        variable a_h1          : integer range 0 to 15;
        variable a_h2          : integer range 0 to 15;
        variable go            : integer range 0 to 2;   -- Advance signal
        variable a_branch_ptr  : unsigned(3 downto 0);
        variable a_bp1         : unsigned(3 downto 0);
        variable a_branch_found: boolean;
        variable a_new_tail    : unsigned(3 downto 0);
        variable a_dist_entry  : unsigned(3 downto 0);
        variable a_dist_tail   : unsigned(3 downto 0);
    begin
        if rising_edge(clk) then
            if rst = '1' then
                t_busy          <= (others => '0');
                t_wb_valid      <= (others => '0');
                t_spec          <= (others => '0');
                t_branch        <= (others => '0');
                t_store         <= (others => '0');
                t_ready         <= (others => '0');
                t_ip            <= (others => (others => '0'));
                t_wb_data       <= (others => (others => '0'));
                t_store_addr    <= (others => (others => '0'));
                t_spec_branch_pc<= (others => (others => '0'));
                t_rr_tag        <= (others => (others => '0'));
                t_ar_dest       <= (others => (others => '0'));
                t_tag_branch    <= (others => (others => '0'));
                t_flag_reg      <= (others => (others => '0'));
                t_flag_tag      <= (others => (others => '0'));
                t_ren_flag      <= (others => (others => '0'));
                head            <= (others => '0');
                tail            <= (others => '0');
                t_flush         <= '0';
                t_flush_tail    <= (others => '0');
            else
                t_flush <= '0';

                if busy1_rob = '1' then  --set busy so that that line is considered to be used
                    a_w1 := to_integer(unsigned(waddr1_rob_disp));
                    t_busy          (a_w1) <= '1';
                    t_ip            (a_w1) <= pc1_rob;
                    t_ar_dest       (a_w1) <= rd1_rob;
                    t_rr_tag        (a_w1) <= rd1_tag_rob;
                    t_flag_reg      (a_w1) <= flag1_rob;
                    t_flag_tag      (a_w1) <= flag1_tag_rob;
                    t_ren_flag      (a_w1) <= flag1_rob;
                    t_wb_data       (a_w1) <= (others => '0');
                    t_wb_valid      (a_w1) <= '0';
                    t_ready         (a_w1) <= '0';
                    t_branch        (a_w1) <= '0';
                    t_store         (a_w1) <= '0';
                    t_tag_branch    (a_w1) <= branch_tag1_in;
                    t_store_addr    (a_w1) <= (others => '0');
                    t_spec          (a_w1) <= speculation;
                    t_spec_branch_pc(a_w1) <= speculation_pc;
                    tail <= unsigned(waddr1_rob_disp) + 1;
                end if;

                if busy2_rob = '1' then  --set busy so that that line is considered to be used
                    a_w2 := to_integer(unsigned(waddr2_rob_disp));
                    t_busy          (a_w2) <= '1';
                    t_ip            (a_w2) <= pc2_rob;
                    t_ar_dest       (a_w2) <= rd2_rob;
                    t_rr_tag        (a_w2) <= rd2_tag_rob;
                    t_flag_reg      (a_w2) <= flag2_rob;
                    t_flag_tag      (a_w2) <= flag2_tag_rob;
                    t_ren_flag      (a_w2) <= flag2_rob;
                    t_wb_data       (a_w2) <= (others => '0');
                    t_wb_valid      (a_w2) <= '0';
                    t_ready         (a_w2) <= '0';
                    t_branch        (a_w2) <= '0';
                    t_store         (a_w2) <= '0';
                    t_tag_branch    (a_w2) <= branch_tag1_in;
                    t_store_addr    (a_w2) <= (others => '0');
                    t_spec          (a_w2) <= speculation;
                    t_spec_branch_pc(a_w2) <= speculation_pc;
                    tail <= unsigned(waddr2_rob_disp) + 1;
                end if;

                -- CDB1 UPDATE
                if data_valid_1 = '1' then
                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_rr_tag(i) = instr_tag_1 then
                            t_wb_data (i) <= alu_out_1;
                            t_wb_valid(i) <= '1';
                            if branch1_in = '1' then
                                t_branch    (i) <= misprediction;
                                t_tag_branch(i) <= branch_tag1_in;
                            end if;
                        end if;
                    end loop;
                    if branch1_in = '1' and misprediction = '0' then
                        for i in 0 to 15 loop
                            if t_busy(i) = '1' and t_spec(i) = '1' and
                               t_spec_branch_pc(i) = pc_branch_in then
                                t_spec(i) <= '0';
                            end if;
                        end loop;
                    end if;
                end if;

                -- CDB2 UPDATE
                if data_valid_2 = '1' then
                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_rr_tag(i) = instr_tag_2 then
                            t_wb_data (i) <= alu_out_2;
                            t_wb_valid(i) <= '1';
                        end if;
                    end loop;
                end if;

                -- CFB UPDATE
                if cfb_valid1 = '1' then
                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_flag_tag(i) = cfb_tag1 then
                            t_ren_flag(i) <= cfb_flag1;
                        end if;
                    end loop;
                end if;

                if cfb_valid2 = '1' then
                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_flag_tag(i) = cfb_tag2 then
                            t_ren_flag(i) <= cfb_flag2;
                        end if;
                    end loop;
                end if;

                if cfb_valid3 = '1' then
                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_flag_tag(i) = cfb_tag3 then
                            t_ren_flag(i) <= cfb_flag3;
                        end if;
                    end loop;
                end if;

                -- ALU3 UPDATE
                if alu3_valid = '1' then
                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_rr_tag(i) = tag3_in then
                            if store_in = '1' then
                                t_store     (i) <= '1';
                                t_store_addr(i) <= alu3_out_in;
                                t_wb_data   (i) <= store_data_in;
                            else
                                t_wb_data(i) <= dmem_read_data;
                            end if;
                            t_wb_valid(i) <= '1';
                        end if;
                    end loop;
                end if;

                -- READY UPDATE
                for i in 0 to 15 loop
                    if t_busy(i) = '1' and t_wb_valid(i) = '1' and t_spec(i) = '0' then
                        t_ready(i) <= '1';
                    end if;
                end loop;

                -- MISPREDICTION
                if misprediction = '1' then
                    a_branch_found := false;
                    a_branch_ptr   := (others => '0');
                    a_new_tail     := (others => '0');

                    for i in 0 to 15 loop
                        if t_busy(i) = '1' and t_ip(i) = misprediction_pc
                           and not a_branch_found then
                            a_branch_found := true;
                            a_branch_ptr   := to_unsigned(i, 4);
                            a_new_tail     := to_unsigned(i, 4) + 1;
                        end if;
                    end loop;

                    if a_branch_found then  --To check if branch came
                        a_bp1 := a_branch_ptr + 1;

                        for i in 0 to 15 loop
                            a_dist_entry := to_unsigned(i, 4) - a_bp1;
                            a_dist_tail  := tail - a_bp1;
                            if a_dist_entry < a_dist_tail then
                                t_busy          (i) <= '0';
                                t_ready         (i) <= '0';
                                t_wb_valid      (i) <= '0';
                                t_spec          (i) <= '0';
                                t_branch        (i) <= '0';
                                t_store         (i) <= '0';
                                t_wb_data       (i) <= (others => '0');
                                t_store_addr    (i) <= (others => '0');
                                t_spec_branch_pc(i) <= (others => '0');
                            end if;
                        end loop;

                        tail         <= a_new_tail;
                        t_flush      <= '1';
                        t_flush_tail <= std_logic_vector(a_new_tail);
                    end if;
                end if;

                -- COMMIT
                a_h1 := to_integer(head);
                a_h2 := to_integer(head + 1);  -- 4-bit add: wraps 15 to 0 matching unsigned behaviour
                go   := 0;                      -- Advance signal

                if t_busy(a_h1) = '1' and t_ready(a_h1) = '1' then
                    t_busy    (a_h1) <= '0';
                    t_ready   (a_h1) <= '0';
                    t_wb_valid(a_h1) <= '0';
                    go := 1;

                    if t_busy(a_h2) = '1' and t_ready(a_h2) = '1' then
                        t_busy    (a_h2) <= '0';
                        t_ready   (a_h2) <= '0';
                        t_wb_valid(a_h2) <= '0';
                        go := 2;
                    end if;
                end if;

                head <= head + go;
            end if;
        end if;
    end process;


    --To send all the signals out during commit
    process(head, t_busy, t_ready, t_store,
            t_ar_dest, t_wb_data, t_store_addr,
            t_ren_flag, t_flag_tag)
        -- h1/h2 computed locally; head is unsigned(3 downto 0) so head+1 is a 4-bit expression
        variable a_h1 : integer range 0 to 15;
        variable a_h2 : integer range 0 to 15;
    begin
        a_h1 := to_integer(head);
        a_h2 := to_integer(head + 1);

        AR_dest_1        <= (others => '0');
        wb_data_1        <= (others => '0');
        commit_1         <= '0';
        store_addr_out_1 <= (others => '0');
        store_data_out_1 <= (others => '0');
        store_valid_1    <= '0';
        flag_out_1       <= (others => '0');
        flag_tag_out_1   <= (others => '0');
        flag_commit_1    <= '0';

        AR_dest_2        <= (others => '0');
        wb_data_2        <= (others => '0');
        commit_2         <= '0';
        store_addr_out_2 <= (others => '0');
        store_data_out_2 <= (others => '0');
        store_valid_2    <= '0';
        flag_out_2       <= (others => '0');
        flag_tag_out_2   <= (others => '0');
        flag_commit_2    <= '0';

        if t_busy(a_h1) = '1' and t_ready(a_h1) = '1' then

            AR_dest_1 <= t_ar_dest(a_h1);
            wb_data_1 <= t_wb_data(a_h1);
            if t_store(a_h1) = '0' then
                commit_1 <= '1';
            else
                store_addr_out_1 <= t_store_addr(a_h1);
                store_data_out_1 <= t_wb_data   (a_h1);
                store_valid_1    <= '1';
            end if;

            flag_out_1     <= t_ren_flag(a_h1);
            flag_tag_out_1 <= t_flag_tag(a_h1);
            flag_commit_1  <= '1';

            if t_busy(a_h2) = '1' and t_ready(a_h2) = '1' then

                AR_dest_2 <= t_ar_dest(a_h2);
                wb_data_2 <= t_wb_data(a_h2);
                if t_store(a_h2) = '0' then
                    commit_2 <= '1';
                else
                    store_addr_out_2 <= t_store_addr(a_h2);
                    store_data_out_2 <= t_wb_data   (a_h2);
                    store_valid_2    <= '1';
                end if;

                flag_out_2     <= t_ren_flag(a_h2);
                flag_tag_out_2 <= t_flag_tag(a_h2);
                flag_commit_2  <= '1';

            end if;
        end if;
    end process;

    flush_out      <= t_flush;
    flush_tail_out <= t_flush_tail;

end architecture rtl;
