library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder_extend_super is
    port (
        clk             : in  std_logic;
        rst             : in  std_logic;

        instr1          : in  std_logic_vector(15 downto 0);
        instr2          : in  std_logic_vector(15 downto 0);

        -- Slot-1 inputs from decoder
        A1_1_in         : in  std_logic_vector(2 downto 0);
        A2_1_in         : in  std_logic_vector(2 downto 0);
        A3_1_in         : in  std_logic_vector(2 downto 0);
        imm_1_in        : in  std_logic_vector(15 downto 0);
        pc_src_1_in     : in  std_logic_vector(1 downto 0);
        pc_en_1_in      : in  std_logic;
        stall_1_in      : in  std_logic;
        alu_control_1_in: in  std_logic_vector(4 downto 0);
        mem_write_1_in  : in  std_logic;

        -- Slot-2 inputs from decoder
        A1_2_in         : in  std_logic_vector(2 downto 0);
        A2_2_in         : in  std_logic_vector(2 downto 0);
        A3_2_in         : in  std_logic_vector(2 downto 0);
        imm_2_in        : in  std_logic_vector(15 downto 0);
        pc_src_2_in     : in  std_logic_vector(1 downto 0);
        pc_en_2_in      : in  std_logic;
        stall_2_in      : in  std_logic;
        alu_control_2_in: in  std_logic_vector(4 downto 0);
        mem_write_2_in  : in  std_logic;

        -- Slot-1 outputs
        A1_1            : out std_logic_vector(2 downto 0);
        A2_1            : out std_logic_vector(2 downto 0);
        A3_1            : out std_logic_vector(2 downto 0);
        imm_1           : out std_logic_vector(15 downto 0);
        pc_src_1        : out std_logic_vector(1 downto 0);
        pc_en_1         : out std_logic;
        stall_1         : out std_logic;
        alu_control_1   : out std_logic_vector(4 downto 0);
        mem_write_1     : out std_logic;
        flag_lw_1       : out std_logic;
        flag_sw_1       : out std_logic;
        
        -- Slot-2 outputs
        A1_2            : out std_logic_vector(2 downto 0);
        A2_2            : out std_logic_vector(2 downto 0);
        A3_2            : out std_logic_vector(2 downto 0);
        imm_2           : out std_logic_vector(15 downto 0);
        pc_src_2        : out std_logic_vector(1 downto 0);
        pc_en_2         : out std_logic;
        stall_2         : out std_logic;
        alu_control_2   : out std_logic_vector(4 downto 0);
        mem_write_2     : out std_logic;
        flag_lw_2       : out std_logic;
        flag_sw_2       : out std_logic;

        pc1_in            : in  std_logic_vector(15 downto 0);
        pc2_in            : in  std_logic_vector(15 downto 0);

        pc1_out           : out std_logic_vector(15 downto 0);
        pc2_out           : out std_logic_vector(15 downto 0)
    );
end entity decoder_extend_super;

architecture de of decoder_extend_super is

    signal i1          : std_logic_vector(2 downto 0) := "000";
    signal j1          : std_logic_vector(3 downto 0) := "0000";
    signal flag1       : std_logic := '0';
    signal instr_temp1 : std_logic_vector(15 downto 0) := (others => '0');

    signal i2          : std_logic_vector(2 downto 0) := "000";
    signal j2          : std_logic_vector(3 downto 0) := "0000";
    signal flag2       : std_logic := '0';
    signal instr_temp2 : std_logic_vector(15 downto 0) := (others => '0');

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then

                A1_1 <= "000"; 
                A2_1 <= "000"; 
                A3_1 <= "000";
                imm_1 <= (others => '0');
                pc_src_1 <= "00"; 
                pc_en_1 <= '0'; 
                stall_1 <= '0';
                alu_control_1 <= "11111"; 
                mem_write_1 <= '0';
                flag_lw_1 <= '0'; 
                flag_sw_1 <= '0';
                i1 <= "000"; 
                j1 <= "0000"; 
                flag1 <= '0';
                instr_temp1 <= (others => '0');
                -- Slot 2 reset
                A1_2 <= "000"; 
                A2_2 <= "000"; 
                A3_2 <= "000";
                imm_2 <= (others => '0');
                pc_src_2 <= "00"; 
                pc_en_2 <= '0'; 
                stall_2 <= '0';
                alu_control_2 <= "11111"; 
                mem_write_2 <= '0';
                flag_lw_2 <= '0'; 
                flag_sw_2 <= '0';
                i2 <= "000"; 
                j2 <= "0000"; 
                flag2 <= '0';
                instr_temp2 <= (others => '0');

                pc1_out <= x"0000"; 
                pc2_out <= x"0000";

            else

                pc1_out <= pc1_in; 
                pc2_out <= pc2_in;

                if alu_control_1_in = "10010" then                                      -- LM
                    if instr1(to_integer(unsigned(i1))) = '1' and unsigned(i1) < 8 then
                        A1_1          <= instr1(11 downto 9);
                        A3_1          <= std_logic_vector(to_unsigned(7, 3) - unsigned(i1));
                        imm_1         <= instr_temp1;
                        mem_write_1   <= '0';
                        alu_control_1 <= "10010";
                        if unsigned(i1) = 7 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0';
                            i1 <= "000"; 
                            instr_temp1 <= (others => '0');
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            i1 <= std_logic_vector(unsigned(i1) + 1);
                            instr_temp1 <= std_logic_vector(unsigned(instr_temp1) + 2);
                        end if;
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                    elsif instr1(to_integer(unsigned(i1))) = '0' and unsigned(i1) < 8 then
                        alu_control_1 <= "11111";
                        if unsigned(i1) = 7 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0'; 
                            i1 <= "000";
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            i1 <= std_logic_vector(unsigned(i1) + 1);
                        end if;
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0'; 
                        instr_temp1 <= instr_temp1;
                    else
                        i1 <= "000"; 
                        pc_src_1 <= "00"; 
                        pc_en_1 <= '1'; 
                        stall_1 <= '0';
                        instr_temp1 <= (others => '0'); 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                    end if;

                elsif alu_control_1_in = "10011" then                           -- LMF
                    if unsigned(j1) = 0 and flag1 = '0' then
                        A1_1       <= instr1(11 downto 9);
                        A3_1       <= std_logic_vector(resize((to_unsigned(8, 4) - unsigned(j1)), 3));
                        imm_1      <= instr_temp1;
                        mem_write_1   <= '0';
                        alu_control_1 <= "10011";
                        pc_src_1 <= "00"; 
                        pc_en_1 <= '0'; 
                        stall_1 <= '1';
                        flag_lw_1 <= '1';
                        instr_temp1 <= std_logic_vector(unsigned(instr_temp1) + 2);
                        flag1 <= '1';
                    elsif instr1(to_integer(unsigned(j1))) = '1' and unsigned(j1) < 9 then
                        A1_1      <= instr1(11 downto 9);
                        A3_1      <= std_logic_vector(resize((to_unsigned(8, 4) - unsigned(j1)), 3));
                        imm_1     <= instr_temp1;
                        mem_write_1   <= '0';
                        alu_control_1 <= "10011";
                        flag1 <= '0'; 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                        if unsigned(j1) = 8 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0';
                            j1 <= "0000"; 
                            instr_temp1 <= (others => '0');
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            j1 <= std_logic_vector(unsigned(j1) + 1);
                            instr_temp1 <= std_logic_vector(unsigned(instr_temp1) + 2);
                            flag_sw_1 <= '0'; 
                            flag_lw_1 <= '0';
                        end if;
                    elsif instr1(to_integer(unsigned(j1))) = '0' and unsigned(j1) < 9 then
                        alu_control_1 <= "11111";
                        flag1 <= '0'; 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                        if unsigned(j1) = 8 then
                            pc_src_1 <= "00";
                            pc_en_1 <= '1'; 
                            stall_1 <= '0'; 
                            j1 <= "0000";
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            j1 <= std_logic_vector(unsigned(j1) + 1);
                        end if;
                        instr_temp1 <= instr_temp1;
                    else
                        j1 <= "0000"; 
                        flag1 <= '0'; 
                        pc_src_1 <= "00"; 
                        pc_en_1 <= '1'; 
                        stall_1 <= '0';
                        instr_temp1 <= (others => '0'); 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                    end if;

                elsif alu_control_1_in = "10100" then                           -- SM
                    if instr1(to_integer(unsigned(i1))) = '1' and unsigned(i1) < 8 then
                        A1_1      <= instr1(11 downto 9);
                        A2_1      <= std_logic_vector(to_unsigned(7, 3) - unsigned(i1));
                        imm_1      <= instr_temp1;
                        mem_write_1   <= '1';
                        alu_control_1 <= "10100";
                        if unsigned(i1) = 7 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0';
                            i1 <= "000"; 
                            instr_temp1 <= (others => '0');
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            i1 <= std_logic_vector(unsigned(i1) + 1);
                            instr_temp1 <= std_logic_vector(unsigned(instr_temp1) + 2);
                        end if;
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                    elsif instr1(to_integer(unsigned(i1))) = '0' and unsigned(i1) < 8 then
                        mem_write_1 <= '0'; alu_control_1 <= "11111";
                        if unsigned(i1) = 7 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0'; 
                            i1 <= "000";
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            i1 <= std_logic_vector(unsigned(i1) + 1);
                        end if;
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0'; 
                        instr_temp1 <= instr_temp1;
                    else
                        i1 <= "000"; 
                        pc_src_1 <= "00"; 
                        pc_en_1 <= '1'; 
                        stall_1 <= '0';
                        instr_temp1 <= (others => '0'); 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                    end if;

                elsif alu_control_1_in = "10101" then                           -- SMF
                    if unsigned(j1) = 0 and flag1 = '0' then
                        A1_1       <= instr1(11 downto 9);
                        A2_1       <= std_logic_vector(resize(to_unsigned(8, 4) - unsigned(j1), 3));
                        imm_1         <= instr_temp1;
                        mem_write_1   <= '1';
                        alu_control_1 <= "10101";
                        pc_src_1 <= "00"; 
                        pc_en_1 <= '0'; 
                        stall_1 <= '1';
                        flag_sw_1 <= '1';
                        instr_temp1 <= std_logic_vector(unsigned(instr_temp1) + 2);
                        flag1 <= '1';
                    elsif instr1(to_integer(unsigned(j1))) = '1' and unsigned(j1) < 9 then
                        A1_1          <= instr1(11 downto 9);
                        A2_1          <= std_logic_vector(resize((to_unsigned(8, 4) - unsigned(j1)), 3));
                        imm_1         <= instr_temp1;
                        mem_write_1   <= '1';
                        alu_control_1 <= "10101";
                        flag1 <= '0'; 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                        if unsigned(j1) = 8 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0';
                            j1 <= "0000"; 
                            instr_temp1 <= (others => '0');
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            j1 <= std_logic_vector(unsigned(j1) + 1);
                            instr_temp1 <= std_logic_vector(unsigned(instr_temp1) + 2);
                        end if;
                    elsif instr1(to_integer(unsigned(j1))) = '0' and unsigned(j1) < 9 then
                        mem_write_1 <= '0'; 
                        alu_control_1 <= "11111";
                        flag1 <= '0'; 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                        if unsigned(j1) = 8 then
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '1'; 
                            stall_1 <= '0'; 
                            j1 <= "0000";
                        else
                            pc_src_1 <= "00"; 
                            pc_en_1 <= '0'; 
                            stall_1 <= '1';
                            j1 <= std_logic_vector(unsigned(j1) + 1);
                        end if;
                        instr_temp1 <= instr_temp1;
                    else
                        j1 <= "0000"; 
                        pc_src_1 <= "00"; 
                        pc_en_1 <= '1'; 
                        stall_1 <= '0';
                        flag1 <= '0'; 
                        flag_sw_1 <= '0'; 
                        flag_lw_1 <= '0';
                        instr_temp1 <= (others => '0');
                    end if;

                else
                    -- Normal pass-through slot 1
                    A1_1 <= A1_1_in; 
                    A2_1 <= A2_1_in; 
                    A3_1 <= A3_1_in;
                    imm_1 <= imm_1_in; 
                    pc_src_1 <= pc_src_1_in;
                    pc_en_1 <= pc_en_1_in; 
                    stall_1 <= stall_1_in;
                    mem_write_1 <= mem_write_1_in; 
                    alu_control_1 <= alu_control_1_in;
                    i1 <= "000"; 
                    j1 <= "0000"; 
                    instr_temp1 <= (others => '0');
                    flag1 <= '0'; 
                    flag_sw_1 <= '0'; 
                    flag_lw_1 <= '0';
                end if;

                if alu_control_1_in = "10010" or alu_control_1_in = "10011" or
                   alu_control_1_in = "10100" or alu_control_1_in = "10101" then
                    -- Slot 1 expanding — kill slot 2, reset its state
                    A1_2 <= "000"; 
                    A2_2 <= "000"; 
                    A3_2 <= "000";
                    imm_2 <= (others => '0'); 
                    pc_src_2 <= "00";
                    pc_en_2 <= '0'; 
                    stall_2 <= '1';
                    alu_control_2 <= "11111"; 
                    mem_write_2 <= '0';
                    flag_lw_2 <= '0'; 
                    flag_sw_2 <= '0';
                    i2 <= "000"; 
                    j2 <= "0000"; 
                    flag2 <= '0'; 
                    instr_temp2 <= (others => '0');

                elsif alu_control_2_in = "10010" then                           -- LM on slot 2
                    -- Also kill slot 1 outputs (overwrite what slot-1 block just wrote)
                    A1_1 <= "000"; 
                    A2_1 <= "000"; 
                    A3_1 <= "000";
                    imm_1 <= (others => '0'); 
                    pc_src_1 <= "00";
                    pc_en_1 <= '0'; 
                    stall_1 <= '1';
                    alu_control_1 <= "11111"; 
                    mem_write_1 <= '0';
                    flag_lw_1 <= '0'; 
                    flag_sw_1 <= '0';
                    i1 <= "000"; 
                    j1 <= "0000"; 
                    flag1 <= '0'; 
                    instr_temp1 <= (others => '0');

                    if instr2(to_integer(unsigned(i2))) = '1' and unsigned(i2) < 8 then
                        A1_2      <= instr2(11 downto 9);
                        A3_2      <= std_logic_vector(to_unsigned(7, 3) - unsigned(i2));
                        imm_2     <= instr_temp2;
                        mem_write_2   <= '0';
                        alu_control_2 <= "10010";
                        if unsigned(i2) = 7 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0';
                            i2 <= "000"; 
                            instr_temp2 <= (others => '0');
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            i2 <= std_logic_vector(unsigned(i2) + 1);
                            instr_temp2 <= std_logic_vector(unsigned(instr_temp2) + 2);
                        end if;
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                    elsif instr2(to_integer(unsigned(i2))) = '0' and unsigned(i2) < 8 then
                        alu_control_2 <= "11111";
                        if unsigned(i2) = 7 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0'; 
                            i2 <= "000";
                        else
                            pc_src_2 <= "00"; pc_en_2 <= '0'; stall_2 <= '1';
                            i2 <= std_logic_vector(unsigned(i2) + 1);
                        end if;
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0'; 
                        instr_temp2 <= instr_temp2;
                    else
                        i2 <= "000"; 
                        pc_src_2 <= "00"; 
                        pc_en_2 <= '1'; 
                        stall_2 <= '0';
                        instr_temp2 <= (others => '0'); 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                    end if;

                elsif alu_control_2_in = "10011" then                           -- LMF on slot 2
                    -- Kill slot 1
                    A1_1 <= "000"; 
                    A2_1 <= "000"; 
                    A3_1 <= "000";
                    imm_1 <= (others => '0'); 
                    pc_src_1 <= "00";
                    pc_en_1 <= '0'; 
                    stall_1 <= '1';
                    alu_control_1 <= "11111"; 
                    mem_write_1 <= '0';
                    flag_lw_1 <= '0'; 
                    flag_sw_1 <= '0';
                    i1 <= "000"; 
                    j1 <= "0000"; 
                    flag1 <= '0'; 
                    instr_temp1 <= (others => '0');

                    if unsigned(j2) = 0 and flag2 = '0' then
                        A1_2      <= instr2(11 downto 9);
                        A3_2       <= std_logic_vector(resize((to_unsigned(8, 4) - unsigned(j2)), 3));
                        imm_2         <= instr_temp2;
                        mem_write_2   <= '0';
                        alu_control_2 <= "10011";
                        pc_src_2 <= "00"; pc_en_2 <= '0'; stall_2 <= '1';
                        flag_lw_2 <= '1';
                        instr_temp2 <= std_logic_vector(unsigned(instr_temp2) + 2);
                        flag2 <= '1';
                    elsif instr2(to_integer(unsigned(j2))) = '1' and unsigned(j2) < 9 then
                        A1_2          <= instr2(11 downto 9);
                        A3_2          <= std_logic_vector(resize((to_unsigned(8, 4) - unsigned(j2)), 3));
                        imm_2         <= instr_temp2;
                        mem_write_2   <= '0';
                        alu_control_2 <= "10011";
                        flag2 <= '0'; 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                        if unsigned(j2) = 8 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0';
                            j2 <= "0000"; 
                            instr_temp2 <= (others => '0');
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            j2 <= std_logic_vector(unsigned(j2) + 1);
                            instr_temp2 <= std_logic_vector(unsigned(instr_temp2) + 2);
                            flag_sw_2 <= '0'; 
                            flag_lw_2 <= '0';
                        end if;
                    elsif instr2(to_integer(unsigned(j2))) = '0' and unsigned(j2) < 9 then
                        alu_control_2 <= "11111";
                        flag2 <= '0'; 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                        if unsigned(j2) = 8 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0'; 
                            j2 <= "0000";
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            j2 <= std_logic_vector(unsigned(j2) + 1);
                        end if;
                        instr_temp2 <= instr_temp2;
                    else
                        j2 <= "0000"; 
                        flag2 <= '0'; 
                        pc_src_2 <= "00"; 
                        pc_en_2 <= '1'; 
                        stall_2 <= '0';
                        instr_temp2 <= (others => '0'); 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                    end if;

                elsif alu_control_2_in = "10100" then                           -- SM on slot 2
                    -- Kill slot 1
                    A1_1 <= "000"; 
                    A2_1 <= "000"; 
                    A3_1 <= "000";
                    imm_1 <= (others => '0'); 
                    pc_src_1 <= "00";
                    pc_en_1 <= '0'; 
                    stall_1 <= '1';
                    alu_control_1 <= "11111"; 
                    mem_write_1 <= '0';
                    flag_lw_1 <= '0'; 
                    flag_sw_1 <= '0';
                    i1 <= "000"; 
                    j1 <= "0000"; 
                    flag1 <= '0'; 
                    instr_temp1 <= (others => '0');

                    if instr2(to_integer(unsigned(i2))) = '1' and unsigned(i2) < 8 then
                        A1_2          <= instr2(11 downto 9);
                        A2_2          <= std_logic_vector(to_unsigned(7, 3) - unsigned(i2));
                        imm_2         <= instr_temp2;
                        mem_write_2   <= '1';
                        alu_control_2 <= "10100";
                        if unsigned(i2) = 7 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0';
                            i2 <= "000"; 
                            instr_temp2 <= (others => '0');
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            i2 <= std_logic_vector(unsigned(i2) + 1);
                            instr_temp2 <= std_logic_vector(unsigned(instr_temp2) + 2);
                        end if;
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                    elsif instr2(to_integer(unsigned(i2))) = '0' and unsigned(i2) < 8 then
                        mem_write_2 <= '0'; 
                        alu_control_2 <= "11111";
                        if unsigned(i2) = 7 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0'; 
                            i2 <= "000";
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            i2 <= std_logic_vector(unsigned(i2) + 1);
                        end if;
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0'; 
                        instr_temp2 <= instr_temp2;
                    else
                        i2 <= "000"; 
                        pc_src_2 <= "00"; 
                        pc_en_2 <= '1'; 
                        stall_2 <= '0';
                        instr_temp2 <= (others => '0'); 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                    end if;

                elsif alu_control_2_in = "10101" then                           -- SMF on slot 2
                    -- Kill slot 1
                    A1_1 <= "000"; 
                    A2_1 <= "000"; 
                    A3_1 <= "000";
                    imm_1 <= (others => '0'); 
                    pc_src_1 <= "00";
                    pc_en_1 <= '0'; 
                    stall_1 <= '1';
                    alu_control_1 <= "11111"; 
                    mem_write_1 <= '0';
                    flag_lw_1 <= '0'; 
                    flag_sw_1 <= '0';
                    i1 <= "000"; 
                    j1 <= "0000"; 
                    flag1 <= '0'; 
                    instr_temp1 <= (others => '0');

                    if unsigned(j2) = 0 and flag2 = '0' then
                        A1_2          <= instr2(11 downto 9);
                        A2_2          <= std_logic_vector(resize(to_unsigned(8, 4) - unsigned(j2), 3));
                        imm_2         <= instr_temp2;
                        mem_write_2   <= '1';
                        alu_control_2 <= "10101";
                        pc_src_2 <= "00"; 
                        pc_en_2 <= '0'; 
                        stall_2 <= '1';
                        flag_sw_2 <= '1';
                        instr_temp2 <= std_logic_vector(unsigned(instr_temp2) + 2);
                        flag2 <= '1';
                    elsif instr2(to_integer(unsigned(j2))) = '1' and unsigned(j2) < 9 then
                        A1_2          <= instr2(11 downto 9);
                        A2_2          <= std_logic_vector(resize((to_unsigned(8, 4) - unsigned(j2)), 3));
                        imm_2         <= instr_temp2;
                        mem_write_2   <= '1';
                        alu_control_2 <= "10101";
                        flag2 <= '0'; 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                        if unsigned(j2) = 8 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0';
                            j2 <= "0000"; 
                            instr_temp2 <= (others => '0');
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            j2 <= std_logic_vector(unsigned(j2) + 1);
                            instr_temp2 <= std_logic_vector(unsigned(instr_temp2) + 2);
                        end if;
                    elsif instr2(to_integer(unsigned(j2))) = '0' and unsigned(j2) < 9 then
                        mem_write_2 <= '0'; 
                        alu_control_2 <= "11111";
                        flag2 <= '0'; 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                        if unsigned(j2) = 8 then
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '1'; 
                            stall_2 <= '0'; 
                            j2 <= "0000";
                        else
                            pc_src_2 <= "00"; 
                            pc_en_2 <= '0'; 
                            stall_2 <= '1';
                            j2 <= std_logic_vector(unsigned(j2) + 1);
                        end if;
                        instr_temp2 <= instr_temp2;
                    else
                        j2 <= "0000"; 
                        pc_src_2 <= "00"; 
                        pc_en_2 <= '1'; 
                        stall_2 <= '0';
                        flag2 <= '0'; 
                        flag_sw_2 <= '0'; 
                        flag_lw_2 <= '0';
                        instr_temp2 <= (others => '0');
                    end if;

                else
                    -- Normal pass-through slot 2
                    A1_2 <= A1_2_in; 
                    A2_2 <= A2_2_in; 
                    A3_2 <= A3_2_in;
                    imm_2 <= imm_2_in; 
                    pc_src_2 <= pc_src_2_in;
                    pc_en_2 <= pc_en_2_in; 
                    stall_2 <= stall_2_in;
                    mem_write_2 <= mem_write_2_in; 
                    alu_control_2 <= alu_control_2_in;
                    i2 <= "000"; j2 <= "0000";
                     instr_temp2 <= (others => '0');
                    flag2 <= '0'; flag_sw_2 <= '0';
                     flag_lw_2 <= '0';
                end if;

            end if;
        end if;
    end process;

end architecture de;
