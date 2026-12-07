library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instruction_memory is
    port (
        pc   : in  std_logic_vector(15 downto 0);
        instr1_out : out std_logic_vector(15 downto 0);
        instr2_out : out std_logic_vector(15 downto 0)
    );
end entity instruction_memory;

architecture rtl of instruction_memory is

    type imem_array is array (0 to 65535) of std_logic_vector(7 downto 0);

    function init_imem return imem_array is
        variable mem : imem_array;
    begin
        for i in 0 to 65535 loop
            mem(i) := (others => '0');
        end loop;

        mem(0) := x"14";
        mem(1) := x"C8";
        mem(2) := x"13";
        mem(3) := x"62";
        mem(4) := x"1D";
        mem(5) := x"C8";
--        mem(6)  := x"12";
--        mem(7)  := x"A8";
--        mem(8)  := x"18";
--        mem(9)  := x"F0";
--        mem(10) := x"1B";
--        mem(11) := x"B8";

--        nand
--        mem(12) := x"24";
--        mem(13) := x"C8";
--        mem(14) := x"23";
--        mem(15) := x"60";
--        mem(16) := x"2D";
--        mem(17) := x"C8";
--        mem(18) := x"22";
--        mem(19) := x"A8";
--        mem(20) := x"28";
--        mem(21) := x"F0";
--        mem(22) := x"2B";
--        mem(23) := x"B8";

--        And
--        mem(24) := x"14";
--        mem(25) := x"C8";
--        mem(26) := x"13";
--        mem(27) := x"60";
--        mem(28) := x"1D";
--        mem(29) := x"C8";
--        mem(30) := x"12";
--        mem(31) := x"A8";
--        mem(32) := x"18";
--        mem(33) := x"F0";
--        mem(34) := x"1B";
--        mem(35) := x"B8";

--        Nand
--        mem(36) := x"24";
--        mem(37) := x"C8";
--        mem(38) := x"23";
--        mem(39) := x"60";
--        mem(40) := x"2D";
--        mem(41) := x"C8";
--        mem(42) := x"22";
--        mem(43) := x"A8";
--        mem(44) := x"28";
--        mem(45) := x"F0";
--        mem(46) := x"2B";
--        mem(47) := x"B8";

        return mem;
    end function;

    constant imem : imem_array := init_imem;

begin

    process(pc)
        variable pc_v : integer;
    begin
        pc_v       := to_integer(unsigned(pc));
        instr1_out <= imem(pc_v)     & imem(pc_v + 1);  --Byte addressable
        instr2_out <= imem(pc_v + 2) & imem(pc_v + 3);
    end process;

end architecture rtl;
