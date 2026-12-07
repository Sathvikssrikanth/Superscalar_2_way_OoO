library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity store_buffer is
    port (
        clk : in  std_logic;
        rst : in  std_logic;
        -- From ROB
        store_valid_1  : in  std_logic;
        store_addr_in_1: in  std_logic_vector(15 downto 0);
        store_data_in_1: in  std_logic_vector(15 downto 0);
        store_valid_2  : in  std_logic;
        store_addr_in_2: in  std_logic_vector(15 downto 0);
        store_data_in_2: in  std_logic_vector(15 downto 0);
        -- To memory
        store_addr_out : out std_logic_vector(15 downto 0);
        store_data_out : out std_logic_vector(15 downto 0);
        store_we       : out std_logic;  
        full           : out std_logic;
        empty          : out std_logic
    );
    
end entity store_buffer;
architecture SB of store_buffer is
    type buf_array is array(0 to 7) of std_logic_vector(15 downto 0);
    signal addr_buf : buf_array := (others => (others => '0'));
    signal data_buf : buf_array := (others => (others => '0'));
    signal head  : integer range 0 to 7 := 0;
    signal tail  : integer range 0 to 7 := 0;
    signal count : integer range 0 to 8   := 0;
begin
    full  <= '1' when count = 8 else '0';
    empty <= '1' when count = 0     else '0';
    process(clk)
        variable t_tail  : integer range 0 to 7;
        variable t_count : integer range 0 to 8;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                head           <= 0;
                tail           <= 0;
                count          <= 0;
                store_we       <= '0';
                store_addr_out <= (others => '0');
                store_data_out <= (others => '0');
            else
                store_we <= '0';
                t_tail   := tail;
                t_count  := count;
                if store_valid_1 = '1' and t_count < 8 then
                    addr_buf(t_tail) <= store_addr_in_1;
                    data_buf(t_tail) <= store_data_in_1;
                    t_tail  := (t_tail + 1) mod 8;
                    t_count := t_count + 1;
                end if;
                if store_valid_2 = '1' and t_count < 8 then
                    addr_buf(t_tail) <= store_addr_in_2;
                    data_buf(t_tail) <= store_data_in_2;
                    t_tail  := (t_tail + 1);
                    t_count := t_count + 1;
                end if;
                if t_count > 0 then
                    store_addr_out <= addr_buf(head);
                    store_data_out <= data_buf(head);
                    store_we       <= '1';
                    head    <= (head + 1);
                    t_count := t_count - 1;
                end if;
                tail  <= t_tail;
                count <= t_count;
            end if;
        end if;
    end process;
end architecture SB;