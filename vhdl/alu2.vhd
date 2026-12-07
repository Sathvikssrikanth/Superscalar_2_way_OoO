library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity alu2 is
    port (
        a        : in  std_logic_vector(15 downto 0);   
        b        : in  std_logic_vector(15 downto 0);   
        imm2        : in  std_logic_vector(15 downto 0);   -- sign-extended immediate
        alu_control : in  std_logic_vector(4  downto 0);
        flag2_in    : in  std_logic_vector(7  downto 0);   -- (carry_in, zero_in)
        tag2       : in  std_logic_vector(3 downto 0);   -- instruction tag (ROB index)

        alu2_out   : out std_logic_vector(15 downto 0);   -- result
        flag2_out  : out std_logic_vector(7  downto 0);   -- (carry_out, zero_out)
        tag2_out   : out std_logic_vector(3 downto 0)    
    );
end entity alu2;

architecture alu2_main of alu2 is
begin

    process(a, b, imm2, alu_control, flag2_in, tag2)
        variable t_a      : signed(15 downto 0);
        variable t_b      : signed(15 downto 0);
        variable t_alu_out   : signed(15 downto 0);
        variable t_carry_out : std_logic;
        variable t_zero_out  : std_logic;
        variable t_temp      : signed(16 downto 0);
        variable carry_in    : std_logic;
        variable zero_in   : std_logic;
        variable t_imm     : signed(16 downto 0);
    begin
        t_a   := signed(a);          
        t_b   := signed(b);
        t_imm    := resize(signed(imm2), 17);
        carry_in := flag2_in(1);
        zero_in  := flag2_in(0);

        t_alu_out   := (others => '0');     --Default
        t_carry_out := carry_in;
        t_zero_out  := zero_in;

        case to_integer(unsigned(alu_control)) is

            when 0 =>   -- ADA 
                t_temp      := resize(t_a, 17) + resize(t_b, 17);
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);

            when 1 =>   -- ADC 
                if carry_in = '1' then
                    t_temp      := resize(t_a, 17) + resize(t_b, 17);
                    t_carry_out := t_temp(16);
                    t_alu_out   := t_temp(15 downto 0);
                end if;

            when 2 =>   -- ADZ 
                if zero_in = '1' then
                    t_temp      := resize(t_a, 17) + resize(t_b, 17);
                    t_carry_out := t_temp(16);
                    t_alu_out   := t_temp(15 downto 0);
                end if;

            when 3 =>   -- AWC
                t_temp := resize(t_a, 17) + resize(t_b, 17);
                if carry_in = '1' then
                    t_temp := t_temp + 1;
                end if;
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);


            when 4 =>   -- ACA 
                t_temp      := resize(t_a, 17) + resize(not t_b, 17);
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);

            when 5 =>   -- ACC 
                if carry_in = '1' then
                    t_temp      := resize(t_a, 17) + resize(not t_b, 17);
                    t_carry_out := t_temp(16);
                    t_alu_out   := t_temp(15 downto 0);
                end if;

            when 6 =>   -- ACZ 
                if zero_in = '1' then
                    t_temp := resize(t_a, 17) + resize(not t_b, 17);
                    if carry_in = '1' then
                        t_temp := t_temp + 1;
                    end if;
                    t_carry_out := t_temp(16);
                    t_alu_out   := t_temp(15 downto 0);
                end if;

            when 7 =>   -- ACW 
                t_temp := resize(t_a, 17) + resize(not t_b, 17);
                if carry_in = '1' then
                    t_temp := t_temp + 1;
                end if;
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);

            when 8 =>   -- ADI 
                t_temp      := resize(t_a, 17) + t_imm;
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);

            -- ---- NAND family ----

            when 9 =>   -- NDU 
                t_alu_out := not(t_a and t_b);

            when 10 =>  -- NDC
                if carry_in = '1' then
                    t_alu_out := not(t_a and t_b);
                end if;

            when 11 =>  -- NDZ 
                if zero_in = '1' then
                    t_alu_out := not(t_a and t_b);
                end if;

            when 12 =>  -- NCU 
                t_alu_out := not(t_a and not t_b);

            when 13 =>  -- NCC : ~(RA & ~RB)  if carry set
                if carry_in = '1' then
                    t_alu_out := not(t_a and not t_b);
                end if;

            when 14 =>  -- NCZ 
                if zero_in = '1' then
                    t_alu_out := not(t_a and not t_b);
                end if;

            when 15 =>  -- LLI 
                t_alu_out := t_a + signed(imm2);

            when others =>
                t_alu_out   := (others => '0');
                t_carry_out := carry_in;
                t_zero_out  := zero_in;

        end case;

        --Zero Flag Update

        if to_integer(unsigned(alu_control)) <= 15 then
            if t_alu_out = to_signed(0, 16) then
                t_zero_out := '1';
            else
                t_zero_out := '0';
            end if;
        end if;

        alu2_out  <= std_logic_vector(t_alu_out);
        flag2_out <= "000000" & t_carry_out & t_zero_out;
        tag2_out  <= tag2;

    end process;

end architecture alu2_main;