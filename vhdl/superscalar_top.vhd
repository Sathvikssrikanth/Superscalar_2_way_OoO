library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity superscalar_top is
    port (
        clk : in std_logic;
        rst : in std_logic;

        -- System Outputs

        pc_out_sim            : out std_logic_vector(15 downto 0);
        instr1_sim            : out std_logic_vector(15 downto 0);
        instr2_sim            : out std_logic_vector(15 downto 0);
        issue_valid1_sim      : out std_logic;
        issue_valid2_sim      : out std_logic;
        issue_data1_sim       : out std_logic_vector(97 downto 0);
        issue_data2_sim       : out std_logic_vector(97 downto 0);
        alu_out_1_sim         : out std_logic_vector(15 downto 0);
        alu_out_2_sim         : out std_logic_vector(15 downto 0);
        instr_tag_1_sim       : out std_logic_vector(3 downto 0);
        instr_tag_2_sim       : out std_logic_vector(3 downto 0);
        data_valid_1_sim      : out std_logic;
        data_valid_2_sim      : out std_logic;
        cfb_flag1_sim         : out std_logic_vector(7 downto 0);
        cfb_flag2_sim         : out std_logic_vector(7 downto 0);
        cfb_flag3_sim         : out std_logic_vector(7 downto 0);
        cfb_tag1_sim          : out std_logic_vector(3 downto 0);
        cfb_tag2_sim          : out std_logic_vector(3 downto 0);
        cfb_tag3_sim          : out std_logic_vector(3 downto 0);
        cfb_valid1_sim        : out std_logic;
        cfb_valid2_sim        : out std_logic;
        cfb_valid3_sim        : out std_logic;
        commit_1_sim          : out std_logic;
        commit_2_sim          : out std_logic;
        AR_dest_1_sim         : out std_logic_vector(2 downto 0);
        AR_dest_2_sim         : out std_logic_vector(2 downto 0);
        RR_1_sim              : out std_logic_vector(15 downto 0);
        RR_2_sim              : out std_logic_vector(15 downto 0);
        branch_sim            : out std_logic;
        branch_tag_sim        : out std_logic_vector(2 downto 0);
        mispredicted_sim      : out std_logic;
        allow_fetch_sim       : out std_logic;
        stall_rob_sim         : out std_logic
    );
end entity superscalar_top;

architecture rtl of superscalar_top is

    signal pc_imm2          : std_logic_vector(15 downto 0);
    signal pc_src           : std_logic_vector(1 downto 0);
    signal pc               : std_logic_vector(15 downto 0);
    signal alu1_out         : std_logic_vector(15 downto 0);
    signal alu1_b           : std_logic_vector(15 downto 0);
    signal bp_pc            : std_logic_vector(15 downto 0);
    signal pc_en            : std_logic;
    signal stall1           : std_logic;
    signal stall2           : std_logic;
    signal pc_in            : std_logic_vector(15 downto 0);
    signal pc_out_ex        : std_logic_vector(15 downto 0);
    signal pc_out           : std_logic_vector(15 downto 0);
    signal pc_incr          : std_logic_vector(15 downto 0);
    signal pc_plus2_sig     : std_logic_vector(15 downto 0);
    signal mispredicted_nt  : std_logic;
    signal instr1           : std_logic_vector(15 downto 0);
    signal instr2           : std_logic_vector(15 downto 0);
    signal pc1_f            : std_logic_vector(15 downto 0);
    signal I1_f             : std_logic_vector(15 downto 0);
    signal I2_f             : std_logic_vector(15 downto 0);
    signal pc2_f            : std_logic_vector(15 downto 0);
    signal pc1_d            : std_logic_vector(15 downto 0);
    signal I1_d             : std_logic_vector(15 downto 0);
    signal I2_d             : std_logic_vector(15 downto 0);
    signal pc2_d            : std_logic_vector(15 downto 0);
    signal pc1_temp         : std_logic_vector(15 downto 0);
    signal pc2_temp         : std_logic_vector(15 downto 0);
    signal A1_1             : std_logic_vector(2 downto 0);
    signal A2_1             : std_logic_vector(2 downto 0);
    signal A3_1             : std_logic_vector(2 downto 0);
    signal imm_1            : std_logic_vector(15 downto 0);
    signal pc_src_1         : std_logic_vector(1 downto 0);
    signal pc_en_1          : std_logic;
    signal stall_1          : std_logic;
    signal alu_control_1    : std_logic_vector(4 downto 0);
    signal A1_2             : std_logic_vector(2 downto 0);
    signal A2_2             : std_logic_vector(2 downto 0);
    signal A3_2             : std_logic_vector(2 downto 0);
    signal imm_2            : std_logic_vector(15 downto 0);
    signal pc_src_2         : std_logic_vector(1 downto 0);
    signal pc_en_2          : std_logic;
    signal stall_2          : std_logic;
    signal alu_control_2    : std_logic_vector(4 downto 0);
    signal pc1_dp           : std_logic_vector(15 downto 0);
    signal pc2_dp           : std_logic_vector(15 downto 0);
    signal A1_1_dp          : std_logic_vector(2 downto 0);
    signal A2_1_dp          : std_logic_vector(2 downto 0);
    signal A3_1_dp          : std_logic_vector(2 downto 0);
    signal imm_1_dp         : std_logic_vector(15 downto 0);
    signal pc_src_1_dp      : std_logic_vector(1 downto 0);
    signal pc_en_1_dp       : std_logic;
    signal alu_control_1_dp : std_logic_vector(4 downto 0);
    signal A1_2_dp          : std_logic_vector(2 downto 0);
    signal A2_2_dp          : std_logic_vector(2 downto 0);
    signal A3_2_dp          : std_logic_vector(2 downto 0);
    signal imm_2_dp         : std_logic_vector(15 downto 0);
    signal pc_src_2_dp      : std_logic_vector(1 downto 0);
    signal pc_en_2_dp       : std_logic;
    signal alu_control_2_dp : std_logic_vector(4 downto 0);
    signal AR_dest_1        : std_logic_vector(2 downto 0);
    signal AR_dest_2        : std_logic_vector(2 downto 0);
    signal RR_1             : std_logic_vector(15 downto 0);
    signal RR_2             : std_logic_vector(15 downto 0);
    signal commit_1         : std_logic;
    signal commit_2         : std_logic;
    signal alu_out_1        : std_logic_vector(15 downto 0);
    signal alu_out_2        : std_logic_vector(15 downto 0);
    signal instr_tag_1      : std_logic_vector(3 downto 0);
    signal instr_tag_2      : std_logic_vector(3 downto 0);
    signal data_valid_1     : std_logic;
    signal data_valid_2     : std_logic;
    signal cfb_flag1        : std_logic_vector(7 downto 0);
    signal cfb_flag2        : std_logic_vector(7 downto 0);
    signal cfb_flag3        : std_logic_vector(7 downto 0);
    signal cfb_tag1         : std_logic_vector(3 downto 0);
    signal cfb_tag2         : std_logic_vector(3 downto 0);
    signal cfb_tag3         : std_logic_vector(3 downto 0);
    signal cfb_valid1       : std_logic;
    signal cfb_valid2       : std_logic;
    signal cfb_valid3       : std_logic;
    signal busy1_rob        : std_logic;
    signal busy2_rob        : std_logic;
    signal pc1_rob          : std_logic_vector(15 downto 0);
    signal pc2_rob          : std_logic_vector(15 downto 0);
    signal rd1_rob          : std_logic_vector(2 downto 0);
    signal rd2_rob          : std_logic_vector(2 downto 0);
    signal rd1_tag_rob      : std_logic_vector(3 downto 0);
    signal rd2_tag_rob      : std_logic_vector(3 downto 0);
    signal waddr1_rob_disp  : std_logic_vector(3 downto 0);
    signal waddr2_rob_disp  : std_logic_vector(3 downto 0);
    signal flag_data1_rob   : std_logic_vector(7 downto 0);
    signal flag_data2_rob   : std_logic_vector(7 downto 0);
    signal flag_tag1_rob    : std_logic_vector(3 downto 0);
    signal flag_tag2_rob    : std_logic_vector(3 downto 0);
    signal allow_fetch      : std_logic;
    signal issue_data1      : std_logic_vector(97 downto 0);
    signal issue_data2      : std_logic_vector(97 downto 0);
    signal issue_valid1     : std_logic;
    signal issue_valid2     : std_logic;
    signal flag_in_1        : std_logic_vector(7 downto 0);
    signal flag_in_2        : std_logic_vector(7 downto 0);
    signal alu1_a           : std_logic_vector(15 downto 0);
    signal imm1             : std_logic_vector(15 downto 0);
    signal flag1_in         : std_logic_vector(7 downto 0);
    signal alu_opcode1      : std_logic_vector(4 downto 0);
    signal instr_tag1_alu   : std_logic_vector(3 downto 0);
    signal pc_instr         : std_logic_vector(15 downto 0);
    signal branch_ex        : std_logic;
    signal flag1_out        : std_logic_vector(7 downto 0);
    signal branch           : std_logic;
    signal branch_tag       : std_logic_vector(2 downto 0);
    signal tag1_out         : std_logic_vector(3 downto 0);
    signal pc_branch        : std_logic_vector(15 downto 0);
    signal alu2_a           : std_logic_vector(15 downto 0);
    signal alu2_b           : std_logic_vector(15 downto 0);
    signal imm2             : std_logic_vector(15 downto 0);
    signal flag2_in         : std_logic_vector(7 downto 0);
    signal alu_opcode2      : std_logic_vector(4 downto 0);
    signal instr_tag2_alu   : std_logic_vector(3 downto 0);
    signal alu2_out         : std_logic_vector(15 downto 0);
    signal flag2_out        : std_logic_vector(7 downto 0);
    signal tag2_out         : std_logic_vector(3 downto 0);
    signal alu3_a           : std_logic_vector(15 downto 0);
    signal alu3_b           : std_logic_vector(15 downto 0);
    signal imm3             : std_logic_vector(15 downto 0);
    signal flag3_in         : std_logic_vector(7 downto 0);
    signal alu_opcode3      : std_logic_vector(4 downto 0);
    signal instr_tag3_alu   : std_logic_vector(3 downto 0);
    signal alu3_out         : std_logic_vector(15 downto 0);
    signal flag3_out        : std_logic_vector(7 downto 0);
    signal tag3_out         : std_logic_vector(3 downto 0);
    signal store_sig        : std_logic;
    signal store_data_alu   : std_logic_vector(15 downto 0);
    signal store_valid      : std_logic;
    signal store_valid_1    : std_logic;
    signal store_valid_2    : std_logic;
    signal store_addr_out_1 : std_logic_vector(15 downto 0);
    signal store_addr_out_2 : std_logic_vector(15 downto 0);
    signal store_data_out_1 : std_logic_vector(15 downto 0);
    signal store_data_out_2 : std_logic_vector(15 downto 0);
    signal store_addr       : std_logic_vector(15 downto 0);
    signal store_data       : std_logic_vector(15 downto 0);
    signal store_we         : std_logic;
    signal speculation_pc   : std_logic_vector(15 downto 0);
    signal speculation      : std_logic;
    signal mispredicted     : std_logic;
    signal mispredicted_pc  : std_logic_vector(15 downto 0);
    signal dmem_read_data   : std_logic_vector(15 downto 0);
    signal dep1             : std_logic;
    signal dep2             : std_logic;
    signal dep3             : std_logic;
    signal dep4             : std_logic;
    signal dep5             : std_logic;
    signal dep6             : std_logic;
    signal dep7             : std_logic;
    signal dep8             : std_logic;
    signal dep9             : std_logic;
    signal stall_rob        : std_logic;

begin

    pc_en <= pc_en_1 and pc_en_2 and allow_fetch and (not stall_rob);

    pc_mux : entity work.mux41
        port map (
            a   => bp_pc,
            b   => pc_imm2,
            c   => alu1_out,
            d   => alu1_b,
            sel => pc_src,
            y   => pc_in
        );

    pc_main : entity work.PC_reg
        port map (
            clk     => clk,
            rst     => rst,
            pc_en   => pc_en,
            stall1  => stall1,
            stall2  => stall2,
            flush1  => '0',
            flush2  => '0',
            pc_in   => pc_in,
            pc_out  => pc_out,
            pc_incr => pc_incr
        );

    u_pc_plus2 : entity work.pc_plus2
        port map (
            pc_in  => pc_out,
            pc_out => pc_plus2_sig
        );

    imem : entity work.instruction_memory
        port map (
            pc          => pc_out,
            instr1_out  => instr1,
            instr2_out  => instr2
        );

    PR1 : entity work.pipeline_reg1
        port map (
            clk    => clk,
            reset  => rst,
            pc1_f  => pc_out,
            I1_f   => instr1,
            I2_f   => instr2,
            pc2_f  => pc_plus2_sig,
            stall1 => stall1,
            stall2 => stall2,
            flush  => '0',
            pc1_d  => pc1_d,
            I1_d   => I1_d,
            I2_d   => I2_d,
            pc2_d  => pc2_d
        );

    Controller : entity work.controller_super
        port map (
            clk           => clk,
            rst           => rst,
            instr1        => I1_d,
            instr2        => I2_d,
            pc1_in        => pc1_d,
            pc2_in        => pc2_d,
            A1_1          => A1_1,
            A2_1          => A2_1,
            A3_1          => A3_1,
            imm_1         => imm_1,
            pc_src_1      => pc_src_1,
            pc_en_1       => pc_en_1,
            stall_1       => stall1,
            alu_control_1 => alu_control_1,
            mem_write_1   => open,
            flag_lw_1     => open,
            flag_sw_1     => open,
            A1_2          => A1_2,
            A2_2          => A2_2,
            A3_2          => A3_2,
            imm_2         => imm_2,
            pc_src_2      => pc_src_2,
            pc_en_2       => pc_en_2,
            stall_2       => stall2,
            alu_control_2 => alu_control_2,
            mem_write_2   => open,
            flag_lw_2     => open,
            flag_sw_2     => open,
            dep1          => dep1,
            dep2          => dep2,
            dep3          => dep3,
            dep4          => dep4,
            dep5          => dep5,
            dep6          => dep6,
            dep7          => dep7,
            dep8          => dep8,
            dep9          => dep9,
            pc1_out       => pc1_temp,
            pc2_out       => pc2_temp
        );

    PR2 : entity work.pipeline_reg2
        port map (
            clk               => clk,
            reset             => rst,
            pc1_d             => pc1_temp,
            pc2_d             => pc2_temp,
            A1_1_d            => A1_1,
            A2_1_d            => A2_1,
            A3_1_d            => A3_1,
            imm_1_d           => imm_1,
            pc_src_1_d        => pc_src_1,
            pc_en_1_d         => pc_en_1,
            alu_control_1_d   => alu_control_1,
            mem_write_1_d     => '0',
            A1_2_d            => A1_2,
            A2_2_d            => A2_2,
            A3_2_d            => A3_2,
            imm_2_d           => imm_2,
            pc_src_2_d        => pc_src_2,
            pc_en_2_d         => pc_en_2,
            alu_control_2_d   => alu_control_2,
            mem_write_2_d     => '0',
            flush             => '0',
            pc1_dp            => pc1_dp,
            pc2_dp            => pc2_dp,
            A1_1_dp           => A1_1_dp,
            A2_1_dp           => A2_1_dp,
            A3_1_dp           => A3_1_dp,
            imm_1_dp          => imm_1_dp,
            pc_src_1_dp       => pc_src_1_dp,
            pc_en_1_dp        => pc_en_1_dp,
            alu_control_1_dp  => alu_control_1_dp,
            mem_write_1_dp    => open,
            A1_2_dp           => A1_2_dp,
            A2_2_dp           => A2_2_dp,
            A3_2_dp           => A3_2_dp,
            imm_2_dp          => imm_2_dp,
            pc_src_2_dp       => pc_src_2_dp,
            pc_en_2_dp        => pc_en_2_dp,
            alu_control_2_dp  => alu_control_2_dp,
            mem_write_2_dp    => open
        );

    dispatch : entity work.dispatch_top
        port map (
            clk              => clk,
            reset            => rst,
            rs1_1            => A1_1_dp,
            rs2_1            => A2_1_dp,
            rd_1             => A3_1_dp,
            imm1             => imm_1_dp,
            alu1             => alu_control_1_dp,
            pc1              => pc1_dp,
            rs1_2            => A1_2_dp,
            rs2_2            => A2_2_dp,
            rd_2             => A3_2_dp,
            imm2             => imm_2_dp,
            alu2             => alu_control_2_dp,
            pc2              => pc2_dp,
            AR_dest_1        => AR_dest_1,
            AR_dest_2        => AR_dest_2,
            RR_1             => RR_1,
            RR_2             => RR_2,
            commit_1         => commit_1,
            commit_2         => commit_2,
            alu_out_1        => alu_out_1,
            alu_out_2        => alu_out_2,
            instr_tag_1      => instr_tag_1,
            instr_tag_2      => instr_tag_2,
            data_valid_1     => data_valid_1,
            data_valid_2     => data_valid_2,
            cfb_flag1        => cfb_flag1,
            cfb_flag2        => cfb_flag2,
            cfb_flag3        => cfb_flag3,
            cfb_tag1         => cfb_tag1,
            cfb_tag2         => cfb_tag2,
            cfb_tag3         => cfb_tag3,
            cfb_valid1       => cfb_valid1,
            cfb_valid2       => cfb_valid2,
            cfb_valid3       => cfb_valid3,
            busy1_rob        => busy1_rob,
            busy2_rob        => busy2_rob,
            pc1_rob          => pc1_rob,
            pc2_rob          => pc2_rob,
            rd1_rob          => rd1_rob,
            rd2_rob          => rd2_rob,
            rd1_tag_rob      => rd1_tag_rob,
            rd2_tag_rob      => rd2_tag_rob,
            waddr1_rob_disp  => waddr1_rob_disp,
            waddr2_rob_disp  => waddr2_rob_disp,
            flag1_rob        => flag_data1_rob,
            flag2_rob        => flag_data2_rob,
            flag1_tag_rob    => flag_tag1_rob,
            flag2_tag_rob    => flag_tag2_rob,
            allow_fetch      => allow_fetch,
            issue_data1      => issue_data1,
            issue_data2      => issue_data2,
            issue_valid1     => issue_valid1,
            issue_valid2     => issue_valid2
        );

    scheduler_inst : entity work.scheduler
        port map (
            instr_valid_1  => issue_valid1,
            opcode_1       => issue_data1(95 downto 91),
            oprA_1         => issue_data1(90 downto 75),
            oprB_1         => issue_data1(74 downto 59),
            dest_1         => issue_data1(48 downto 45),
            imm_1          => issue_data1(44 downto 29),
            pc_1           => issue_data1(28 downto 13),
            flag_in_1      => flag_in_1,
            instr_valid_2  => issue_valid2,
            opcode_2       => issue_data2(95 downto 91),
            oprA_2         => issue_data2(90 downto 75),
            oprB_2         => issue_data2(74 downto 59),
            dest_2         => issue_data2(48 downto 45),
            imm_2          => issue_data2(44 downto 29),
            pc_2           => issue_data2(28 downto 13),
            flag_in_2      => flag_in_2,
            alu1_a         => alu1_a,
            alu1_b         => alu1_b,
            imm1           => imm1,
            flag1_in       => flag1_in,
            alu_control_1  => alu_opcode1,
            instr_tag_1    => instr_tag1_alu,
            pc_instr       => pc_instr,
            branch_ex      => branch_ex,
            alu2_a         => alu2_a,
            alu2_b         => alu2_b,
            imm2           => imm2,
            flag2_in       => flag2_in,
            alu_control_2  => alu_opcode2,
            instr_tag_2    => instr_tag2_alu,
            alu3_a         => alu3_a,
            alu3_b         => alu3_b,
            imm3           => imm3,
            flag3_in       => flag3_in,
            alu_control_3  => alu_opcode3,
            instr_tag_3    => instr_tag3_alu,
            stall_out      => open
        );

    ALU_1 : entity work.alu1
        port map (
            a           => alu1_a,
            b           => alu1_b,
            imm1        => imm1,
            alu_control => alu_opcode1,
            flag1_in    => flag1_in,
            tag1        => instr_tag1_alu,
            pc_in       => pc_instr,
            alu1_out    => alu1_out,
            flag1_out   => flag1_out,
            branch      => branch,
            branch_tag  => branch_tag,
            tag1_out    => tag1_out,
            pc_out      => pc_branch,
            pc_imm2     => pc_imm2,
            pc_src      => pc_src
        );

    ALU_2 : entity work.alu2
        port map (
            a           => alu2_a,
            b           => alu2_b,
            imm2        => imm2,
            alu_control => alu_opcode2,
            flag2_in    => flag2_in,
            tag2        => instr_tag2_alu,
            alu2_out    => alu2_out,
            flag2_out   => flag2_out,
            tag2_out    => tag2_out
        );

    ALU_3 : entity work.alu3
        port map (
            a           => alu3_a,
            b           => alu3_b,
            imm         => imm3,
            alu_control => alu_opcode3,
            tag3        => instr_tag3_alu,
            alu3_out    => alu3_out,
            flag3_out   => flag3_out,
            tag3_out    => tag3_out,
            store       => store_sig,
            store_data  => store_data_alu,
            valid       => store_valid
        );

    cdb1_inst : entity work.cdb1
        port map (
            clk             => clk,
            rst             => rst,
            alu1_result     => alu1_out,
            tag1_in         => tag1_out,
            data_valid_1_in => '1',
            alu_out_1       => alu_out_1,
            instr_tag_1     => instr_tag_1,
            data_valid_1    => data_valid_1
        );

    cdb2_inst : entity work.cdb2
        port map (
            clk             => clk,
            rst             => rst,
            alu2_result     => alu2_out,
            tag2_in         => tag2_out,
            data_valid_2_in => '1',
            alu_out_2       => alu_out_2,
            instr_tag_2     => instr_tag_2,
            data_valid_2    => data_valid_2
        );

    cfb_inst : entity work.cfb
        port map (
            clk        => clk,
            rst        => rst,
            flag1_in   => flag1_out,
            tag1_in    => tag1_out,
            valid1_in  => '1',
            flag2_in   => flag2_out,
            tag2_in    => tag2_out,
            valid2_in  => '1',
            flag3_in   => flag3_out,
            tag3_in    => tag3_out,
            valid3_in  => '1',
            cfb_flag1  => cfb_flag1,
            cfb_tag1   => cfb_tag1,
            cfb_valid1 => cfb_valid1,
            cfb_flag2  => cfb_flag2,
            cfb_tag2   => cfb_tag2,
            cfb_valid2 => cfb_valid2,
            cfb_flag3  => cfb_flag3,
            cfb_tag3   => cfb_tag3,
            cfb_valid3 => cfb_valid3
        );

    store_buffer_inst : entity work.store_buffer
        port map (
            clk              => clk,
            rst              => rst,
            store_valid_1    => store_valid_1,
            store_addr_in_1  => store_addr_out_1,
            store_data_in_1  => store_data_out_1,
            store_valid_2    => store_valid_2,
            store_addr_in_2  => store_addr_out_2,
            store_data_in_2  => store_data_out_2,
            store_addr_out   => store_addr,
            store_data_out   => store_data,
            store_we         => store_we,
            full             => open,
            empty            => open
        );

    dmem : entity work.data_memory
        port map (
            clk            => clk,
            rst            => rst,
            store_addr     => store_addr,
            alu3_out       => alu3_out,
            store          => store_sig,
            store_we       => store_we,
            store_data     => store_data,
            dmem_read_data => dmem_read_data
        );

    u_rob : entity work.rob
        port map (
            clk              => clk,
            rst              => rst,
            busy1_rob        => busy1_rob,
            pc1_rob          => pc1_rob,
            rd1_rob          => rd1_rob,
            rd1_tag_rob      => rd1_tag_rob,
            flag1_rob        => (others => '0'),
            flag1_tag_rob    => (others => '0'),
            waddr1_rob_disp  => waddr1_rob_disp,
            busy2_rob        => busy2_rob,
            pc2_rob          => pc2_rob,
            rd2_rob          => rd2_rob,
            rd2_tag_rob      => rd2_tag_rob,
            flag2_rob        => (others => '0'),
            flag2_tag_rob    => (others => '0'),
            waddr2_rob_disp  => waddr2_rob_disp,
            speculation      => speculation,
            speculation_pc   => speculation_pc,
            alu_out_1        => alu_out_1,
            instr_tag_1      => instr_tag_1,
            data_valid_1     => data_valid_1,
            branch1_in       => branch,
            branch_tag1_in   => branch_tag,
            pc_branch_in     => pc_branch,
            alu_out_2        => alu_out_2,
            instr_tag_2      => instr_tag_2,
            data_valid_2     => data_valid_2,
            cfb_flag1        => cfb_flag1,
            cfb_tag1         => cfb_tag1,
            cfb_valid1       => cfb_valid1,
            cfb_flag2        => cfb_flag2,
            cfb_tag2         => cfb_tag2,
            cfb_valid2       => cfb_valid2,
            cfb_flag3        => cfb_flag3,
            cfb_tag3         => cfb_tag3,
            cfb_valid3       => cfb_valid3,
            alu3_out_in      => alu3_out,
            store_in         => store_sig,
            store_data_in    => store_data_alu,
            tag3_in          => tag3_out,
            alu3_valid       => store_valid,
            dmem_read_data   => dmem_read_data,
            misprediction    => mispredicted,
            misprediction_pc => mispredicted_pc,
            AR_dest_1        => AR_dest_1,
            wb_data_1        => RR_1,
            commit_1         => commit_1,
            AR_dest_2        => AR_dest_2,
            wb_data_2        => RR_2,
            commit_2         => commit_2,
            flag_out_1       => open,
            flag_tag_out_1   => open,
            flag_commit_1    => open,
            flag_out_2       => open,
            flag_tag_out_2   => open,
            flag_commit_2    => open,
            store_addr_out_1 => store_addr_out_1,
            store_data_out_1 => store_data_out_1,
            store_valid_1    => store_valid_1,
            store_addr_out_2 => store_addr_out_2,
            store_data_out_2 => store_data_out_2,
            store_valid_2    => store_valid_2,
            flush_out        => open,
            flush_tail_out   => open,
            stall            => stall_rob
        );

    bp : entity work.branch_predictor
        port map (
            clk             => clk,
            rst             => rst,
            pc              => pc_out,
            incr_pc         => pc_incr,
            branch_ex       => branch_ex,
            branch          => branch,
            pc_out          => pc_branch,
            pc_imm2         => pc_imm2,
            alu1_b          => alu1_b,
            bp_pc           => bp_pc,
            speculation_pc  => speculation_pc,
            speculation     => speculation,
            mispredicted    => mispredicted,
            mispredicted_nt => mispredicted_nt,
            mispredicted_pc => mispredicted_pc
        );


    pc_out_sim <= pc_out;

    instr1_sim <= instr1;
    instr2_sim <= instr2;

    issue_valid1_sim <= issue_valid1;
    issue_valid2_sim <= issue_valid2;

    issue_data1_sim <= issue_data1;
    issue_data2_sim <= issue_data2;

    alu_out_1_sim <= alu_out_1;
    alu_out_2_sim <= alu_out_2;

    instr_tag_1_sim <= instr_tag_1;
    instr_tag_2_sim <= instr_tag_2;

    data_valid_1_sim <= data_valid_1;
    data_valid_2_sim <= data_valid_2;

    cfb_flag1_sim <= cfb_flag1;
    cfb_flag2_sim <= cfb_flag2;
    cfb_flag3_sim <= cfb_flag3;

    cfb_tag1_sim <= cfb_tag1;
    cfb_tag2_sim <= cfb_tag2;
    cfb_tag3_sim <= cfb_tag3;

    cfb_valid1_sim <= cfb_valid1;
    cfb_valid2_sim <= cfb_valid2;
    cfb_valid3_sim <= cfb_valid3;

    commit_1_sim <= commit_1;
    commit_2_sim <= commit_2;

    AR_dest_1_sim <= AR_dest_1;
    AR_dest_2_sim <= AR_dest_2;

    RR_1_sim <= RR_1;
    RR_2_sim <= RR_2;

    branch_sim <= branch;
    branch_tag_sim <= branch_tag;

    mispredicted_sim <= mispredicted;

    allow_fetch_sim <= allow_fetch;

    stall_rob_sim <= stall_rob;

end architecture rtl;



-- mux41
library ieee;
use ieee.std_logic_1164.all;

entity mux41 is
    port (
        a   : in  std_logic_vector(15 downto 0);
        b   : in  std_logic_vector(15 downto 0);
        c   : in  std_logic_vector(15 downto 0);
        d   : in  std_logic_vector(15 downto 0);
        sel : in  std_logic_vector(1 downto 0);
        y   : out std_logic_vector(15 downto 0)
    );
end entity mux41;

architecture rtl of mux41 is
begin
    process(a, b, c, d, sel)
    begin
        case sel is
            when "00"   => y <= a;
            when "01"   => y <= b;
            when "10"   => y <= c;
            when "11"   => y <= d;
            when others => y <= (others => '0');
        end case;
    end process;
end architecture rtl;
