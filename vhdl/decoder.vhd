library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder is
    port (
        instr1  : in  std_logic_vector(15 downto 0);
        instr2  : in  std_logic_vector(15 downto 0);

        A1_1       : out std_logic_vector(2 downto 0);
        A2_1       : out std_logic_vector(2 downto 0);
        A3_1       : out std_logic_vector(2 downto 0);
        imm_1       : out std_logic_vector(15 downto 0);
        pc_src_1    : out std_logic_vector(1 downto 0);
        pc_en_1       : out std_logic;
        stall_1       : out std_logic;
        alu_control_1 : out std_logic_vector(4 downto 0);
        mem_write_1   : out std_logic;

        A1_2          : out std_logic_vector(2 downto 0);
        A2_2          : out std_logic_vector(2 downto 0);
        A3_2          : out std_logic_vector(2 downto 0);
        imm_2         : out std_logic_vector(15 downto 0);
        pc_src_2      : out std_logic_vector(1 downto 0);
        pc_en_2       : out std_logic;
        stall_2       : out std_logic;
        alu_control_2 : out std_logic_vector(4 downto 0);
        mem_write_2   : out std_logic;

        dep1  : out std_logic;
        dep2  : out std_logic;
        dep3  : out std_logic;
        dep4  : out std_logic;
        dep5  : out std_logic;
        dep6  : out std_logic;
        dep7  : out std_logic;
        dep8  : out std_logic;
        dep9  : out std_logic
    );
end entity decoder;

architecture dec of decoder is

    signal s_A1_1 : std_logic_vector(2 downto 0);
    signal s_A2_1 : std_logic_vector(2 downto 0);
    signal s_A3_1 : std_logic_vector(2 downto 0);
    signal s_A1_2 : std_logic_vector(2 downto 0);
    signal s_A2_2 : std_logic_vector(2 downto 0);
    signal s_A3_2 : std_logic_vector(2 downto 0);

begin

    A1_1 <= s_A1_1;
    A2_1 <= s_A2_1;
    A3_1 <= s_A3_1;
    A1_2 <= s_A1_2;
    A2_2 <= s_A2_2;
    A3_2 <= s_A3_2;

    -- Dependency checks 
    dep1 <= '1' when s_A1_1 = s_A1_2 else '0';
    dep2 <= '1' when s_A1_1 = s_A2_2 else '0';
    dep3 <= '1' when s_A1_1 = s_A3_2 else '0';
    dep4 <= '1' when s_A2_1 = s_A1_2 else '0';
    dep5 <= '1' when s_A2_1 = s_A2_2 else '0';
    dep6 <= '1' when s_A2_1 = s_A3_2 else '0';
    dep7 <= '1' when s_A3_1 = s_A1_2 else '0';
    dep8 <= '1' when s_A3_1 = s_A2_2 else '0';
    dep9 <= '1' when s_A3_1 = s_A3_2 else '0';

process(instr1)
begin

    s_A1_1    <= "000";
    s_A2_1    <= "000";
    s_A3_1    <= "000";
    imm_1      <= (others => '0');
    pc_src_1   <= "00";
    pc_en_1    <= '0';
    stall_1       <= '0';
    mem_write_1   <= '0';
    alu_control_1 <= "11111";  

    case instr1(15 downto 12) is
    when "0001" =>
        s_A1_1    <= instr1(11 downto 9);
        s_A2_1     <= instr1(8 downto 6);
        s_A3_1     <= instr1(5 downto 3);
        pc_src_1   <= "00";
        pc_en_1     <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';

        case instr1(2 downto 0) is
        when "000" => alu_control_1 <= "00000";       --ADA
        when "010" => alu_control_1 <= "00001";
        when "001" => alu_control_1 <= "00010";
        when "011" => alu_control_1 <= "00011";
        when "100" => alu_control_1 <= "00100";
        when "110" => alu_control_1 <= "00101";
        when "101" => alu_control_1 <= "00110";
        when "111" => alu_control_1 <= "00111";
        when others => null;
        end case;

    when "0000" =>
        s_A1_1 <= instr1(11 downto 9);
        s_A3_1 <= instr1(8 downto 6);
        if instr1(5) = '1' then
            imm_1 <= "1111111111" & instr1(5 downto 0);
        else
            imm_1 <= "0000000000" & instr1(5 downto 0);
        end if;
        pc_src_1  <= "00";
        stall_1   <= '0';
        pc_en_1       <= '1';
        mem_write_1   <= '0';
        alu_control_1 <= "01000";

    when "0010" =>
        s_A1_1 <= instr1(11 downto 9);
        s_A2_1 <= instr1(8 downto 6);
        s_A3_1 <= instr1(5 downto 3);
        pc_src_1   <= "00";
        stall_1    <= '0';
        pc_en_1    <= '1';
        mem_write_1   <= '0';

        case instr1(2 downto 0) is
        when "000" => alu_control_1 <= "01001";
        when "010" => alu_control_1 <= "01010";
        when "001" => alu_control_1 <= "01011";
        when "100" => alu_control_1 <= "01100";
        when "110" => alu_control_1 <= "01101";
        when "101" => alu_control_1 <= "01110";
        when others => null;
        end case;

    when "0011" =>
        s_A3_1     <= instr1(11 downto 9);
        imm_1      <= "0000000" & instr1(8 downto 0);
        pc_src_1   <= "00";
        pc_en_1       <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "01111";

    when "0100" =>
        s_A1_1 <= instr1(8 downto 6);
        s_A3_1 <= instr1(11 downto 9);
        if instr1(5) = '1' then
            imm_1 <= "1111111111" & instr1(5 downto 0);
        else
            imm_1 <= "0000000000" & instr1(5 downto 0);
        end if;
        pc_src_1   <= "00";
        stall_1    <= '0';
        pc_en_1    <= '1';
        mem_write_1   <= '0';
        alu_control_1 <= "10000";

    when "0101" =>
        s_A1_1 <= instr1(8 downto 6);
        s_A2_1 <= instr1(11 downto 9);
        if instr1(5) = '1' then
            imm_1 <= "1111111111" & instr1(5 downto 0);
        else
            imm_1 <= "0000000000" & instr1(5 downto 0);
        end if;
        pc_src_1      <= "00";
        stall_1       <= '0';
        pc_en_1       <= '1';
        mem_write_1   <= '1';
        alu_control_1 <= "10001";

    when "0110" =>
        s_A1_1        <= instr1(8 downto 6);
        s_A2_1        <= instr1(11 downto 9);
        imm_1         <= "0000000000" & instr1(5 downto 0);
        pc_src_1      <= "00";
        stall_1       <= '1';
        pc_en_1       <= '0';
        mem_write_1   <= '0';
        case instr1(8) is
            when '0'    => alu_control_1 <= "10010";
            when '1'    => alu_control_1 <= "10011";
            when others => null;
        end case;

    when "0111" =>
        s_A1_1        <= instr1(8 downto 6);
        s_A2_1        <= instr1(11 downto 9);
        imm_1         <= "0000000000" & instr1(5 downto 0);
        pc_src_1      <= "00";
        stall_1       <= '1';
        pc_en_1       <= '1';
        mem_write_1   <= '1';
        case instr1(8) is
            when '0'    => alu_control_1 <= "10100";
            when '1'    => alu_control_1 <= "10101";
            when others => null;
        end case;

    when "1000" =>
        s_A1_1     <= instr1(11 downto 9);
        s_A2_1     <= instr1(8 downto 6);
        imm_1      <= "000000000" & instr1(5 downto 0) & '0';
        pc_src_1   <= "01";
        pc_en_1       <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "10110";

    when "1001" =>
        s_A1_1     <= instr1(11 downto 9);
        s_A2_1     <= instr1(8 downto 6);
        imm_1      <= "000000000" & instr1(5 downto 0) & '0';
        pc_src_1   <= "01";
        pc_en_1    <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "10111";

    when "1010" =>
        s_A1_1     <= instr1(11 downto 9);
        s_A2_1     <= instr1(8 downto 6);
        imm_1      <= "000000000" & instr1(5 downto 0) & '0';
        pc_src_1   <= "01";
        pc_en_1    <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "11000";

    when "1100" =>
        s_A3_1     <= instr1(11 downto 9);
        imm_1      <= "000000" & instr1(8 downto 0) & '0';
        pc_src_1   <= "01";
        pc_en_1    <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "11001";

    when "1101" =>
        s_A2_1     <= instr1(8 downto 6);
        s_A3_1     <= instr1(11 downto 9);
        pc_src_1   <= "11";
        pc_en_1    <= '1';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "11010";

    when "1111" =>
        s_A1_1     <= instr1(11 downto 9);
        imm_1      <= "000000" & instr1(8 downto 0) & '0';
        pc_src_1   <= "10";
        pc_en_1    <= '1';
        stall_1    <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "11011";

    when others =>
        s_A1_1    <= "000";
        s_A2_1    <= "000";
        s_A3_1    <= "000";
        imm_1     <= (others => '0');
        pc_src_1   <= "00";
        pc_en_1       <= '0';
        stall_1       <= '0';
        mem_write_1   <= '0';
        alu_control_1 <= "11111";

    end case;

end process;

process(instr2)
begin

    s_A1_2     <= "000";
    s_A2_2     <= "000";
    s_A3_2     <= "000";
    imm_2      <= (others => '0');
    pc_src_2   <= "00";
    pc_en_2       <= '0';
    stall_2       <= '0';
    mem_write_2   <= '0';
    alu_control_2 <= "11111";

    case instr2(15 downto 12) is
    when "0001" =>
        s_A1_2     <= instr2(11 downto 9);
        s_A2_2     <= instr2(8 downto 6);
        s_A3_2     <= instr2(5 downto 3);
        pc_src_2   <= "00";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';

        case instr2(2 downto 0) is
        when "000" => alu_control_2 <= "00000";
        when "010" => alu_control_2 <= "00001";
        when "001" => alu_control_2 <= "00010";
        when "011" => alu_control_2 <= "00011";
        when "100" => alu_control_2 <= "00100";
        when "110" => alu_control_2 <= "00101";
        when "101" => alu_control_2 <= "00110";
        when "111" => alu_control_2 <= "00111";
        when others => null;
        end case;

    when "0000" =>
        s_A1_2 <= instr2(11 downto 9);
        s_A3_2 <= instr2(8 downto 6);
        if instr2(5) = '1' then
            imm_2 <= "1111111111" & instr2(5 downto 0);
        else
            imm_2 <= "0000000000" & instr2(5 downto 0);
        end if;
        pc_src_2   <= "00";
        stall_2    <= '0';
        pc_en_2       <= '1';
        mem_write_2   <= '0';
        alu_control_2 <= "01000";

    when "0010" =>
        s_A1_2 <= instr2(11 downto 9);
        s_A2_2 <= instr2(8 downto 6);
        s_A3_2 <= instr2(5 downto 3);
        pc_src_2   <= "00";
        stall_2    <= '0';
        pc_en_2       <= '1';
        mem_write_2   <= '0';

        case instr2(2 downto 0) is
        when "000" => alu_control_2 <= "01001";
        when "010" => alu_control_2 <= "01010";
        when "001" => alu_control_2 <= "01011";
        when "100" => alu_control_2 <= "01100";
        when "110" => alu_control_2 <= "01101";
        when "101" => alu_control_2 <= "01110";
        when others => null;
        end case;

    when "0011" =>
        s_A3_2        <= instr2(11 downto 9);
        imm_2         <= "0000000" & instr2(8 downto 0);
        pc_src_2      <= "00";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "01111";

    when "0100" =>
        s_A1_2 <= instr2(8 downto 6);
        s_A3_2 <= instr2(11 downto 9);
        if instr2(5) = '1' then
            imm_2 <= "1111111111" & instr2(5 downto 0);
        else
            imm_2 <= "0000000000" & instr2(5 downto 0);
        end if;
        pc_src_2   <= "00";
        stall_2    <= '0';
        pc_en_2     <= '1';
        mem_write_2   <= '0';
        alu_control_2 <= "10000";

    when "0101" =>
        s_A1_2 <= instr2(8 downto 6);
        s_A2_2 <= instr2(11 downto 9);
        if instr2(5) = '1' then
            imm_2 <= "1111111111" & instr2(5 downto 0);
        else
            imm_2 <= "0000000000" & instr2(5 downto 0);
        end if;
        pc_src_2    <= "00";
        stall_2       <= '0';
        pc_en_2     <= '1';
        mem_write_2   <= '1';
        alu_control_2 <= "10001";

    when "0110" =>
        s_A1_2        <= instr2(8 downto 6);
        s_A2_2     <= instr2(11 downto 9);
        imm_2      <= "0000000000" & instr2(5 downto 0);
        pc_src_2   <= "00";
        stall_2    <= '1';
        pc_en_2       <= '0';
        mem_write_2   <= '0';
        case instr2(8) is
            when '0'    => alu_control_2 <= "10010";
            when '1'    => alu_control_2 <= "10011";
            when others => null;
        end case;

    when "0111" =>
        s_A1_2    <= instr2(8 downto 6);
        s_A2_2    <= instr2(11 downto 9);
        imm_2     <= "0000000000" & instr2(5 downto 0);
        pc_src_2  <= "00";
        stall_2   <= '1';
        pc_en_2       <= '1';
        mem_write_2   <= '1';
        case instr2(8) is
            when '0'    => alu_control_2 <= "10100";
            when '1'    => alu_control_2 <= "10101";
            when others => null;
        end case;

    when "1000" =>
        s_A1_2    <= instr2(11 downto 9);
        s_A2_2    <= instr2(8 downto 6);
        imm_2     <= "000000000" & instr2(5 downto 0) & '0';
        pc_src_2  <= "01";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "10110";

    when "1001" =>
        s_A1_2    <= instr2(11 downto 9);
        s_A2_2    <= instr2(8 downto 6);
        imm_2     <= "000000000" & instr2(5 downto 0) & '0';
        pc_src_2  <= "01";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "10111";

    when "1010" =>
        s_A1_2        <= instr2(11 downto 9);
        s_A2_2        <= instr2(8 downto 6);
        imm_2         <= "000000000" & instr2(5 downto 0) & '0';
        pc_src_2      <= "01";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "11000";

    when "1100" =>
        s_A3_2    <= instr2(11 downto 9);
        imm_2     <= "000000" & instr2(8 downto 0) & '0';
        pc_src_2      <= "01";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "11001";

    when "1101" =>
        s_A2_2        <= instr2(8 downto 6);
        s_A3_2        <= instr2(11 downto 9);
        pc_src_2      <= "11";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "11010";

    when "1111" =>
        s_A1_2        <= instr2(11 downto 9);
        imm_2         <= "000000" & instr2(8 downto 0) & '0';
        pc_src_2      <= "10";
        pc_en_2       <= '1';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "11011";

    when others =>
        s_A1_2        <= "000";
        s_A2_2        <= "000";
        s_A3_2        <= "000";
        imm_2         <= (others => '0');
        pc_src_2      <= "00";
        pc_en_2       <= '0';
        stall_2       <= '0';
        mem_write_2   <= '0';
        alu_control_2 <= "11111";

    end case;

end process;

end architecture dec;
