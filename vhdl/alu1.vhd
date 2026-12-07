library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu1 is  --For AL and Branch
    port (
        a           : in  std_logic_vector(15 downto 0);
        b           : in  std_logic_vector(15 downto 0);
        imm1        : in  std_logic_vector(15 downto 0);
        alu_control : in  std_logic_vector(4  downto 0);
        flag1_in    : in  std_logic_vector(7  downto 0);
        tag1        : in  std_logic_vector(3  downto 0);
        pc_in       : in  std_logic_vector(15 downto 0);

        alu1_out    : out std_logic_vector(15 downto 0);
        flag1_out   : out std_logic_vector(7  downto 0);
        branch      : out std_logic;                      --Tells if Branch is there or no
        branch_tag  : out std_logic_vector(2  downto 0);  -- Branch Tag is generated here and sent to ROB
        tag1_out    : out std_logic_vector(3  downto 0);   --Destination Tag
        pc_out      : out std_logic_vector(15 downto 0);
        pc_imm2     : out std_logic_vector(15 downto 0);

        
        pc_src : out std_logic_vector(1 downto 0)
    );
end entity alu1;

architecture alu1_main of alu1 is
begin

    pc_imm2 <= std_logic_vector(unsigned(pc_in) + unsigned(imm1));   --For branch PC

    process(a, b, imm1, alu_control, flag1_in, tag1)
        variable t_a         : signed(15 downto 0);
        variable t_b         : signed(15 downto 0);
        variable t_alu_out   : signed(15 downto 0);
        variable t_carry_out : std_logic;
        variable t_zero_out  : std_logic;
        variable t_branch    : std_logic;
        variable t_reg_write : std_logic;
        variable t_temp      : signed(16 downto 0);
        variable carry_in    : std_logic;
        variable zero_in     : std_logic;
        variable t_imm       : signed(16 downto 0);
        variable t_branch_tag : std_logic_vector(2 downto 0); 
        variable t_pc_src : std_logic_vector(1 downto 0);
    begin
        t_a       := signed(a);
        t_imm     := '0' & signed(imm1);
        t_b       := signed(b);
        carry_in  := flag1_in(1);
        zero_in   := flag1_in(0);

        t_zero_out   := zero_in;
        t_alu_out    := (others => '0');
        t_carry_out  := carry_in;
        t_branch     := '0';
        t_reg_write  := '0';
        t_branch_tag := (others => '0');
        t_pc_src := "00";

        case to_integer(unsigned(alu_control)) is

        when 0 =>   -- ADA
            t_temp      := resize(t_a, 17) + resize(t_b, 17);
            t_carry_out := t_temp(16);
            t_alu_out   := t_temp(15 downto 0);
            t_reg_write := '1';
            t_pc_src := "00";

        when 1 =>   -- ADC
            if carry_in = '1' then
                t_temp      := resize(t_a, 17) + resize(t_b, 17);
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 2 =>   -- ADZ
            if zero_in = '1' then
                t_temp      := resize(t_a, 17) + resize(t_b, 17);
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 3 =>   -- AWC
            t_temp := resize(t_a, 17) + resize(t_b, 17);
            if carry_in = '1' then
                t_temp := t_temp + 1;
            end if;
            t_carry_out := t_temp(16);
            t_alu_out   := t_temp(15 downto 0);
            t_reg_write := '1';
            t_pc_src := "00";

        when 4 =>   -- ACA
            t_temp      := resize(t_a, 17) + resize(not t_b, 17);
            t_carry_out := t_temp(16);
            t_alu_out   := t_temp(15 downto 0);
            t_reg_write := '1';
            t_pc_src := "00";

        when 5 =>   -- ACC
            if carry_in = '1' then
                t_temp      := resize(t_a, 17) + resize(not t_b, 17);
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 6 =>   -- ACZ
            if zero_in = '1' then
                t_temp := resize(t_a, 17) + resize(not t_b, 17);
                if carry_in = '1' then
                    t_temp := t_temp + 1;
                end if;
                t_carry_out := t_temp(16);
                t_alu_out   := t_temp(15 downto 0);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 7 =>   -- ACW
            t_temp := resize(t_a, 17) + resize(not t_b, 17);
            if carry_in = '1' then
                t_temp := t_temp + 1;
            end if;
            t_carry_out := t_temp(16);
            t_alu_out   := t_temp(15 downto 0);
            t_reg_write := '1';
            t_pc_src := "00";

        when 8 =>   -- ADI
            t_temp      := resize(t_a, 17) + resize(t_imm, 17);
            t_carry_out := t_temp(16);
            t_alu_out   := t_temp(15 downto 0);
            t_reg_write := '1';
            t_pc_src := "00";

        when 9 =>   -- NDU
            t_alu_out   := not(t_a and t_b);
            t_reg_write := '1';
            t_pc_src := "00";

        when 10 =>  -- NDC
            if carry_in = '1' then
                t_alu_out   := not(t_a and t_b);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 11 =>  -- NDZ
            if zero_in = '1' then
                t_alu_out   := not(t_a and t_b);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 12 =>  -- NCU
            t_alu_out   := not(t_a and not t_b);
            t_reg_write := '1';
            t_pc_src := "00";

        when 13 =>  -- NCC
            if carry_in = '1' then
                t_alu_out   := not(t_a and not t_b);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 14 =>  -- NCZ
            if zero_in = '1' then
                t_alu_out   := not(t_a and not t_b);
                t_reg_write := '1';
                t_pc_src := "00";
            end if;

        when 15 =>  -- LLI
            t_alu_out   := t_a + t_imm;
            t_reg_write := '1';
            t_pc_src := "00";

        when 22 =>  -- BEQ
            if t_a = t_b then
                t_branch := '1';
            else
                t_branch := '0';
            end if;
            t_branch_tag := std_logic_vector(unsigned(t_branch_tag) + 1);
            t_pc_src := "01";

        when 23 =>  -- BLT
            if t_a < t_b then
                t_branch := '1';
            else
                t_branch := '0';
            end if;
            t_branch_tag := std_logic_vector(unsigned(t_branch_tag) + 1);
            t_pc_src := "01";

        when 24 =>  -- BLE
            if (t_a < t_b) or (t_a = t_b) then
                t_branch := '1';
            else
                t_branch := '0';
            end if;
            t_branch_tag := std_logic_vector(unsigned(t_branch_tag) + 1);
            t_pc_src := "01";

        when 25 =>  -- JAL
            t_branch    := '1';
            t_reg_write := '1';
            t_branch_tag := std_logic_vector(unsigned(t_branch_tag) + 1);
            t_pc_src := "01";

        when 26 =>  -- JLR
            t_alu_out   := t_a;
            t_branch    := '1';
            t_reg_write := '1';
            t_branch_tag := std_logic_vector(unsigned(t_branch_tag) + 1);
            t_pc_src := "10";

        when 27 =>  -- JRI
            t_alu_out   := t_a + t_imm;
            t_branch    := '1';
            t_branch_tag := std_logic_vector(unsigned(t_branch_tag) + 1);
            t_pc_src := "11";

        when others =>
            t_alu_out   := (others => '0');
            t_carry_out := carry_in;
            t_zero_out  := zero_in;
            t_branch    := '0';
            t_pc_src := "00";

        end case;

        if to_integer(unsigned(alu_control)) <= 15 then
            if t_alu_out = to_signed(0, 16) then
                t_zero_out := '1';
            else
                t_zero_out := '0';
            end if;
        else
            t_zero_out := '0';
        end if;

        alu1_out   <= std_logic_vector(t_alu_out);
        flag1_out  <= "000000" & t_carry_out & t_zero_out;   --Since flag reg is 8 bits
        branch     <= t_branch;
        branch_tag <= t_branch_tag;
        tag1_out   <= tag1;
        pc_out     <= pc_in;
        pc_src <= t_pc_src;      --Generate PC source when branch

    end process;

end architecture alu1_main;