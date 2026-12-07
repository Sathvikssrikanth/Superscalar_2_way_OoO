library ieee;
use ieee.std_logic_1164.all;

entity pipeline_reg1 is
    port (
        clk    : in  std_logic;
        reset  : in  std_logic;

        pc1_f  : in  std_logic_vector(15 downto 0);
        I1_f   : in  std_logic_vector(15 downto 0);  -- First Instr
        I2_f   : in  std_logic_vector(15 downto 0);  --Second Instr
        pc2_f  : in  std_logic_vector(15 downto 0);

        stall1 : in  std_logic;
        stall2 : in  std_logic;
        flush  : in  std_logic;

        pc1_d  : out std_logic_vector(15 downto 0);
        I1_d   : out std_logic_vector(15 downto 0);
        I2_d   : out std_logic_vector(15 downto 0);
        pc2_d  : out std_logic_vector(15 downto 0)
    );
end entity;

architecture pr1 of pipeline_reg1 is

    signal pc1_t : std_logic_vector(15 downto 0) := (others => '0');  
    signal I1_t  : std_logic_vector(15 downto 0) := (others => '0');
    signal I2_t  : std_logic_vector(15 downto 0) := (others => '0');
    signal pc2_t : std_logic_vector(15 downto 0) := (others => '0');

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if (reset = '1') then
                pc1_t <= (others => '0');
                I1_t  <= (others => '0');
                I2_t  <= (others => '0');
                pc2_t <= (others => '0');

            elsif (flush = '1') then
                pc1_t <= (others => '0');
                I1_t  <= (others => '0');
                I2_t  <= (others => '0');
                pc2_t <= (others => '0');

            elsif (stall1 = '1' or stall2 = '1') then   --Stall pipeline
                pc1_t <= pc1_t;
                I1_t  <= I1_t;
                I2_t  <= I2_t;
                pc2_t <= pc2_t;

            else
 
                pc1_t <= pc1_f;
                I1_t  <= I1_f;
                I2_t  <= I2_f;
                pc2_t <= pc2_f;

            end if;
        end if;
    end process;

    pc1_d <= pc1_t;
    I1_d  <= I1_t;
    I2_d  <= I2_t;
    pc2_d <= pc2_t;

end architecture pr1;