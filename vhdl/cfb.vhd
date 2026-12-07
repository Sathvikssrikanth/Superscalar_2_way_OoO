library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity cfb is
    port (
        clk          : in  std_logic;
        rst          : in  std_logic;

        --from ALU1
        flag1_in     : in  std_logic_vector(7  downto 0);
        tag1_in      : in  std_logic_vector(3  downto 0); 
        valid1_in    : in  std_logic;

        -- from ALU2
        flag2_in     : in  std_logic_vector(7  downto 0);
        tag2_in      : in  std_logic_vector(3  downto 0);  
        valid2_in    : in  std_logic;

        -- from ALU3
        flag3_in     : in  std_logic_vector(7  downto 0);
        tag3_in      : in  std_logic_vector(3  downto 0); 
        valid3_in    : in  std_logic;

        -- Broadcast outputs
        cfb_flag1    : out std_logic_vector(7  downto 0);
        cfb_tag1     : out std_logic_vector(3  downto 0);  
        cfb_valid1   : out std_logic;

        cfb_flag2    : out std_logic_vector(7  downto 0);
        cfb_tag2     : out std_logic_vector(3  downto 0);
        cfb_valid2   : out std_logic;

        cfb_flag3    : out std_logic_vector(7  downto 0);
        cfb_tag3     : out std_logic_vector(3  downto 0);
        cfb_valid3   : out std_logic
    );
end entity cfb;

architecture cfb of cfb is
begin
    reg_proc : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                cfb_flag1  <= (others => '0');
                cfb_tag1   <= (others => '0');
                cfb_valid1 <= '0';
                cfb_flag2  <= (others => '0');
                cfb_tag2   <= (others => '0');
                cfb_valid2 <= '0';
                cfb_flag3  <= (others => '0');
                cfb_tag3   <= (others => '0');
                cfb_valid3 <= '0';
            else
                cfb_flag1  <= flag1_in;
                cfb_tag1  <= tag1_in;
                cfb_valid1 <= valid1_in;
                cfb_flag2  <= flag2_in;
                cfb_tag2   <= tag2_in;
                cfb_valid2 <= valid2_in;
                cfb_flag3  <= flag3_in;
                cfb_tag3   <= tag3_in;
                cfb_valid3 <= valid3_in;
            end if;
        end if;
    end process reg_proc;
end architecture cfb;
