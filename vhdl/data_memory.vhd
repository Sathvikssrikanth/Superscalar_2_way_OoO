library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_memory is
    port (
        clk            : in  std_logic;
        rst            : in  std_logic;
        store_addr     : in  std_logic_vector(15 downto 0);
        alu3_out       : in  std_logic_vector(15 downto 0);
        store          : in  std_logic;
        store_we       : in  std_logic;
        store_data     : in  std_logic_vector(15 downto 0);
        dmem_read_data : out std_logic_vector(15 downto 0)
    );
end entity data_memory;

architecture rtl of data_memory is

    type mem_array is array (0 to 32) of std_logic_vector(7 downto 0);
    signal dmem : mem_array;

    signal eff_addr  : std_logic_vector(4 downto 0);
    signal read_addr : std_logic_vector(4 downto 0);

begin

    eff_addr  <= store_addr(4 downto 0) when store = '1' else alu3_out(4 downto 0);
    read_addr <= alu3_out(4 downto 0);

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                for i in 0 to 32 loop
                    dmem(i) <= std_logic_vector(to_unsigned(i, 8));   --Reset condition
                end loop;
                dmem_read_data <= (others => '0');
            else
                if store_we = '1' then
                    dmem(to_integer(unsigned(eff_addr)))     <= store_data(15 downto 8);
                    dmem(to_integer(unsigned(eff_addr)) + 1) <= store_data(7 downto 0);
                end if;
                dmem_read_data <= dmem(to_integer(unsigned(read_addr))) &
                                  dmem((to_integer(unsigned(read_addr)) + 1) mod 32);  --Byte addressable
            end if;
        end if;
    end process;

end architecture rtl;
