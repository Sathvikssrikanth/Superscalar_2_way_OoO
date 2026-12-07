library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cdb1 is
    port (
        clk             : in  std_logic;
        rst             : in  std_logic;

        -- From ALU1
        alu1_result     : in  std_logic_vector(15 downto 0);  -- alu1_out
        tag1_in         : in  std_logic_vector(3  downto 0);  
        data_valid_1_in : in  std_logic;

        -- Broadcast outputs
        alu_out_1       : out std_logic_vector(15 downto 0);
        instr_tag_1     : out std_logic_vector(3  downto 0);  
        data_valid_1    : out std_logic
    );
end entity cdb1;

architecture cdb1 of cdb1 is
begin
    reg_proc : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                alu_out_1    <= (others => '0');
                instr_tag_1  <= (others => '0');
                data_valid_1 <= '0';
            else
                alu_out_1    <= alu1_result;
                instr_tag_1  <= tag1_in;
                data_valid_1 <= data_valid_1_in;
            end if;
        end if;
    end process reg_proc;
end architecture cdb1;
