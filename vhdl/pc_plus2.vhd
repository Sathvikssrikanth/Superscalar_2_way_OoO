
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pc_plus2 is     --To get the PC value of the 2nd instruction
    Port (
        pc_in  : in  std_logic_vector(15 downto 0);
        pc_out : out std_logic_vector(15 downto 0)
    );
end pc_plus2;

architecture pc_plus2 of pc_plus2 is
begin

    pc_out <= std_logic_vector(unsigned(pc_in) + 2);

end pc_plus2;


