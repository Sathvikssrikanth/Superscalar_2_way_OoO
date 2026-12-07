library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity cdb2 is
    port (
        clk             : in  std_logic;
        rst             : in  std_logic;

        -- From ALU2
        alu2_result     : in  std_logic_vector(15 downto 0);  -- alu2_out
        tag2_in         : in  std_logic_vector(3  downto 0); 
        data_valid_2_in : in  std_logic;

        -- Broadcast outputs
        alu_out_2       : out std_logic_vector(15 downto 0);
        instr_tag_2     : out std_logic_vector(3  downto 0);
        data_valid_2    : out std_logic
    );
end entity cdb2;

architecture cdb2 of cdb2 is
begin
    reg_proc : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                alu_out_2    <= (others => '0');
                instr_tag_2  <= (others => '0');
                data_valid_2 <= '0';
            else
                alu_out_2    <= alu2_result;
                instr_tag_2  <= tag2_in;
                data_valid_2 <= data_valid_2_in;
            end if;
        end if;
    end process reg_proc;
end architecture cdb2;
