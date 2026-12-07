library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PC_reg is
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        pc_en   : in  std_logic;
        stall1  : in  std_logic;
        stall2  : in  std_logic;
        flush1  : in  std_logic;
        flush2  : in  std_logic;
        pc_in   : in  std_logic_vector(15 downto 0);
        pc_out  : out std_logic_vector(15 downto 0);
        pc_incr : out std_logic_vector(15 downto 0)
    );
end entity PC_reg;

architecture rtl of PC_reg is

    signal pc_reg       : std_logic_vector(15 downto 0);
    signal stall_global : std_logic;
    signal flush_global : std_logic;

begin

    stall_global <= stall1 or stall2;
    flush_global <= flush1 or flush2;

    process(clk, rst)
    begin
        if rst = '1' then
            pc_reg <= (others => '0');
        elsif rising_edge(clk) then
            if flush_global = '1' then
                pc_reg <= pc_in;
            elsif stall_global = '1' then
                -- hold
            elsif pc_en = '1' then
                pc_reg <= pc_in;
            end if;
        end if;
    end process;

    pc_out  <= pc_reg;
    pc_incr <= std_logic_vector(unsigned(pc_reg) + to_unsigned(4, 16));

end architecture rtl;
