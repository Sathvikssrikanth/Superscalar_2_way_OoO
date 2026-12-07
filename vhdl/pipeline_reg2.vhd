

library ieee;
use ieee.std_logic_1164.all;

entity pipeline_reg2 is
    port (
        clk   : in std_logic;
        reset : in std_logic;
        pc1_d : in std_logic_vector(15 downto 0);
        pc2_d : in std_logic_vector(15 downto 0);

        A1_1_d          : in std_logic_vector(2 downto 0);
        A2_1_d          : in std_logic_vector(2 downto 0);
        A3_1_d          : in std_logic_vector(2 downto 0);
        imm_1_d         : in std_logic_vector(15 downto 0);
        pc_src_1_d      : in std_logic_vector(1 downto 0);
        pc_en_1_d       : in std_logic;
        alu_control_1_d : in std_logic_vector(4 downto 0);
        mem_write_1_d   : in std_logic;

        A1_2_d          : in std_logic_vector(2 downto 0);
        A2_2_d          : in std_logic_vector(2 downto 0);
        A3_2_d          : in std_logic_vector(2 downto 0);
        imm_2_d         : in std_logic_vector(15 downto 0);
        pc_src_2_d      : in std_logic_vector(1 downto 0);
        pc_en_2_d       : in std_logic;
        alu_control_2_d : in std_logic_vector(4 downto 0);
        mem_write_2_d   : in std_logic;

        flush : in std_logic;

        pc1_dp : out std_logic_vector(15 downto 0);
        pc2_dp : out std_logic_vector(15 downto 0);

        A1_1_dp          : out std_logic_vector(2 downto 0);
        A2_1_dp          : out std_logic_vector(2 downto 0);
        A3_1_dp          : out std_logic_vector(2 downto 0);
        imm_1_dp         : out std_logic_vector(15 downto 0);
        pc_src_1_dp      : out std_logic_vector(1 downto 0);
        pc_en_1_dp       : out std_logic;
        alu_control_1_dp : out std_logic_vector(4 downto 0);
        mem_write_1_dp   : out std_logic;

        A1_2_dp          : out std_logic_vector(2 downto 0);
        A2_2_dp          : out std_logic_vector(2 downto 0);
        A3_2_dp          : out std_logic_vector(2 downto 0);
        imm_2_dp         : out std_logic_vector(15 downto 0);
        pc_src_2_dp      : out std_logic_vector(1 downto 0);
        pc_en_2_dp       : out std_logic;
        alu_control_2_dp : out std_logic_vector(4 downto 0);
        mem_write_2_dp   : out std_logic
    );
end entity;

architecture pr2 of pipeline_reg2 is

    signal pc1_t, pc2_t : std_logic_vector(15 downto 0);
    signal A1_1_t, A2_1_t, A3_1_t : std_logic_vector(2 downto 0);
    signal A1_2_t, A2_2_t, A3_2_t : std_logic_vector(2 downto 0);
    signal imm_1_t, imm_2_t : std_logic_vector(15 downto 0);

    signal pc_src_1_t, pc_src_2_t : std_logic_vector(1 downto 0);
    signal pc_en_1_t, pc_en_2_t   : std_logic;

    signal alu_control_1_t, alu_control_2_t : std_logic_vector(4 downto 0);

    signal mem_write_1_t, mem_write_2_t : std_logic;

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if (reset = '1') then
                pc1_t <= (others => '0');
                pc2_t <= (others => '0');

                A1_1_t <= (others => '0'); A2_1_t <= (others => '0'); A3_1_t <= (others => '0');
                A1_2_t <= (others => '0'); A2_2_t <= (others => '0'); A3_2_t <= (others => '0');

                imm_1_t <= (others => '0');
                imm_2_t <= (others => '0');

                pc_src_1_t <= (others => '0'); pc_src_2_t <= (others => '0');
                pc_en_1_t  <= '0'; pc_en_2_t  <= '0';

                alu_control_1_t <= (others => '0');
                alu_control_2_t <= (others => '0');

                mem_write_1_t <= '0';
                mem_write_2_t <= '0';

            elsif (flush = '1') then
                pc1_t <= (others => '0');
                pc2_t <= (others => '0');

                A1_1_t <= (others => '0'); A2_1_t <= (others => '0'); A3_1_t <= (others => '0');
                A1_2_t <= (others => '0'); A2_2_t <= (others => '0'); A3_2_t <= (others => '0');

                imm_1_t <= (others => '0');
                imm_2_t <= (others => '0');

                pc_src_1_t <= (others => '0'); pc_src_2_t <= (others => '0');
                pc_en_1_t  <= '0'; pc_en_2_t  <= '0';

                alu_control_1_t <= (others => '0');
                alu_control_2_t <= (others => '0');

                mem_write_1_t <= '0';
                mem_write_2_t <= '0';

            else
                pc1_t <= pc1_d;
                pc2_t <= pc2_d;

                A1_1_t <= A1_1_d; A2_1_t <= A2_1_d; A3_1_t <= A3_1_d;
                A1_2_t <= A1_2_d; A2_2_t <= A2_2_d; A3_2_t <= A3_2_d;

                imm_1_t <= imm_1_d;
                imm_2_t <= imm_2_d;

                pc_src_1_t <= pc_src_1_d;
                pc_src_2_t <= pc_src_2_d;

                pc_en_1_t <= pc_en_1_d;
                pc_en_2_t <= pc_en_2_d;

                alu_control_1_t <= alu_control_1_d;
                alu_control_2_t <= alu_control_2_d;

                mem_write_1_t <= mem_write_1_d;
                mem_write_2_t <= mem_write_2_d;
            end if;
        end if;
    end process;

    -- OUTPUTS
    pc1_dp <= pc1_t;
    pc2_dp <= pc2_t;

    A1_1_dp <= A1_1_t; A2_1_dp <= A2_1_t; A3_1_dp <= A3_1_t;
    A1_2_dp <= A1_2_t; A2_2_dp <= A2_2_t; A3_2_dp <= A3_2_t;

    imm_1_dp <= imm_1_t;
    imm_2_dp <= imm_2_t;

    pc_src_1_dp <= pc_src_1_t;
    pc_src_2_dp <= pc_src_2_t;

    pc_en_1_dp <= pc_en_1_t;
    pc_en_2_dp <= pc_en_2_t;

    alu_control_1_dp <= alu_control_1_t;
    alu_control_2_dp <= alu_control_2_t;

    mem_write_1_dp <= mem_write_1_t;
    mem_write_2_dp <= mem_write_2_t;

end architecture pr2;