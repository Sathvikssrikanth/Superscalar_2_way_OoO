library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu3 is
    port (
        a       : in  std_logic_vector(15 downto 0);   
        b       : in  std_logic_vector(15 downto 0);   
        imm      : in  std_logic_vector(15 downto 0);   -- sign-extended immediate
        alu_control : in  std_logic_vector(4  downto 0);
        tag3        : in  std_logic_vector(3 downto 0);

        --store_data_in : in  std_logic_vector(15 downto 0);

        alu3_out : out std_logic_vector(15 downto 0);
        flag3_out : out std_logic_vector(7  downto 0);
        tag3_out : out std_logic_vector(3 downto 0);

        store       : out std_logic;
        store_data  : out std_logic_vector(15 downto 0);
        valid    : out std_logic                        --To tell the ROB that ALU1 is sending some data - store / load

    );
end entity alu3;

architecture alu3_main of alu3 is
begin

    process(a, b, imm, alu_control, tag3)
        variable t_a      : unsigned(15 downto 0);
        variable t_b      : unsigned(15 downto 0);
        variable t_imm    : unsigned(15 downto 0);
        variable t_addr     : unsigned(15 downto 0);
        variable t_zero_out : std_logic;
        variable t_store    : std_logic;
        variable t_store_data : std_logic_vector(15 downto 0);
        variable t_valid    : std_logic;
    begin
        t_a   := unsigned(a);
        t_b   := unsigned(b);
        t_imm := unsigned(imm);

        --  defaults 
        t_addr       := (others => '0');
        t_zero_out   := '0';
        t_store      := '0';
        t_store_data := (others => '0');
        t_valid := '0';

        case to_integer(unsigned(alu_control)) is

            when 16 =>   -- LW
                t_addr := t_a + t_imm;
                t_valid := '1';

            when 17 =>   -- SW
                t_addr := t_a + t_imm;            --Address calc, b will have store address
                t_store := '1';
                t_store_data := std_logic_vector(t_b);
                t_valid := '1';

            when 18 =>   -- LM
                t_addr := t_a + t_imm;
                t_valid := '1';

            when 20 =>   -- SM
                t_addr := t_a + t_imm;
                t_store := '1';
                t_store_data := std_logic_vector(t_b);
                t_valid := '1';

            when 19 =>   -- LMF 
                t_addr := t_a + t_imm;
                t_valid := '1';
                
            when 21 =>   -- SMF
                t_addr := t_a;
                t_store := '1';
                t_store_data := std_logic_vector(t_b);
                t_valid := '1';

            when others =>
                t_addr := (others => '0');
                t_valid := '0';

        end case;

        if t_addr = to_unsigned(0, 16) then
            t_zero_out := '1';
        else
            t_zero_out := '0';
        end if;

        alu3_out   <= std_logic_vector(t_addr);
        flag3_out  <= "0000000" & t_zero_out;
        tag3_out   <= tag3;
        store      <= t_store;
        store_data <= t_store_data;
        valid   <= t_valid;

    end process;

end architecture alu3_main;