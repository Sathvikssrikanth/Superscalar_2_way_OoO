library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controller_super is
    port (
        clk             : in  std_logic;
        rst             : in  std_logic;

        instr1          : in  std_logic_vector(15 downto 0);
        instr2          : in  std_logic_vector(15 downto 0);

        -- Slot-1 outputs
        A1_1            : out std_logic_vector(2 downto 0);
        A2_1            : out std_logic_vector(2 downto 0);
        A3_1            : out std_logic_vector(2 downto 0);
        imm_1           : out std_logic_vector(15 downto 0);
        pc_src_1        : out std_logic_vector(1 downto 0);
        pc_en_1         : out std_logic;
        stall_1         : out std_logic;
        alu_control_1   : out std_logic_vector(4 downto 0);
        mem_write_1     : out std_logic;
        flag_lw_1       : out std_logic;
        flag_sw_1       : out std_logic;

        -- Slot-2 outputs
        A1_2            : out std_logic_vector(2 downto 0);
        A2_2            : out std_logic_vector(2 downto 0);
        A3_2            : out std_logic_vector(2 downto 0);
        imm_2           : out std_logic_vector(15 downto 0);
        pc_src_2        : out std_logic_vector(1 downto 0);
        pc_en_2         : out std_logic;
        stall_2         : out std_logic;
        alu_control_2   : out std_logic_vector(4 downto 0);
        mem_write_2     : out std_logic;
        flag_lw_2       : out std_logic;
        flag_sw_2       : out std_logic;

        -- Dependency flags (straight from decoder)
        dep1            : out std_logic;
        dep2            : out std_logic;
        dep3            : out std_logic;
        dep4            : out std_logic;
        dep5            : out std_logic;
        dep6            : out std_logic;
        dep7            : out std_logic;
        dep8            : out std_logic;
        dep9            : out std_logic;
        pc1_in        : in  std_logic_vector(15 downto 0);
        pc2_in        : in  std_logic_vector(15 downto 0);
        pc1_out       : out std_logic_vector(15 downto 0);
        pc2_out       : out std_logic_vector(15 downto 0)
    );
end entity controller_super;

architecture rtl of controller_super is

    signal w_A1_1          : std_logic_vector(2 downto 0);
    signal w_A2_1          : std_logic_vector(2 downto 0);
    signal w_A3_1          : std_logic_vector(2 downto 0);
    signal w_imm_1         : std_logic_vector(15 downto 0);
    signal w_pc_src_1      : std_logic_vector(1 downto 0);
    signal w_pc_en_1       : std_logic;
    signal w_stall_1       : std_logic;
    signal w_alu_control_1 : std_logic_vector(4 downto 0);
    signal w_mem_write_1   : std_logic;
    signal w_A1_2          : std_logic_vector(2 downto 0);
    signal w_A2_2          : std_logic_vector(2 downto 0);
    signal w_A3_2          : std_logic_vector(2 downto 0);
    signal w_imm_2         : std_logic_vector(15 downto 0);
    signal w_pc_src_2      : std_logic_vector(1 downto 0);
    signal w_pc_en_2       : std_logic;
    signal w_stall_2       : std_logic;
    signal w_alu_control_2 : std_logic_vector(4 downto 0);
    signal w_mem_write_2   : std_logic;

begin

    d1 : entity work.decoder
        port map (
            instr1   => instr1,
            instr2   => instr2,
            A1_1   => w_A1_1,
            A2_1   => w_A2_1,
            A3_1   => w_A3_1,
            imm_1  => w_imm_1,
            pc_src_1 => w_pc_src_1,
            pc_en_1  => w_pc_en_1,
            stall_1  => w_stall_1,
            alu_control_1 => w_alu_control_1,
            mem_write_1   => w_mem_write_1,
            A1_2     => w_A1_2,
            A2_2     => w_A2_2,
            A3_2     => w_A3_2,
            imm_2    => w_imm_2,
            pc_src_2 => w_pc_src_2,
            pc_en_2  => w_pc_en_2,
            stall_2  => w_stall_2,
            alu_control_2 => w_alu_control_2,
            mem_write_2   => w_mem_write_2,
            dep1 => dep1,
            dep2 => dep2,
            dep3 => dep3,
            dep4 => dep4,
            dep5 => dep5,
            dep6 => dep6,
            dep7 => dep7,
            dep8 => dep8,
            dep9 => dep9
        );

    d2 : entity work.decoder_extend_super
        port map (
            clk   => clk,
            rst   => rst,
            instr1 => instr1,
            instr2 => instr2,
            A1_1_in  => w_A1_1,
            A2_1_in  => w_A2_1,
            A3_1_in  => w_A3_1,
            imm_1_in => w_imm_1,
            pc_src_1_in => w_pc_src_1,
            pc_en_1_in  => w_pc_en_1,
            stall_1_in  => w_stall_1,
            alu_control_1_in  => w_alu_control_1,
            mem_write_1_in   => w_mem_write_1,
            A1_2_in  => w_A1_2,
            A2_2_in  => w_A2_2,
            A3_2_in  => w_A3_2,
            imm_2_in     => w_imm_2,
            pc_src_2_in  => w_pc_src_2,
            pc_en_2_in   => w_pc_en_2,
            stall_2_in   => w_stall_2,
            alu_control_2_in  => w_alu_control_2,
            mem_write_2_in    => w_mem_write_2,
            A1_1   => A1_1,
            A2_1   => A2_1,
            A3_1   => A3_1,
            imm_1  => imm_1,
            pc_src_1  => pc_src_1,
            pc_en_1   => pc_en_1,
            stall_1   => stall_1,
            alu_control_1   => alu_control_1,
            mem_write_1 => mem_write_1,
            flag_lw_1   => flag_lw_1,
            flag_sw_1    => flag_sw_1,
            A1_2  => A1_2,
            A2_2  => A2_2,
            A3_2  => A3_2,
            imm_2    => imm_2,
            pc_src_2  => pc_src_2,
            pc_en_2   => pc_en_2,
            stall_2   => stall_2,
            alu_control_2 => alu_control_2,
            mem_write_2  => mem_write_2,
            flag_lw_2  => flag_lw_2,
            flag_sw_2  => flag_sw_2,
            pc1_in  => pc1_in,
            pc2_in  => pc2_in,
            pc1_out => pc1_out,
            pc2_out => pc2_out
        );

end architecture rtl;
