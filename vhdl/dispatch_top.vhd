library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dispatch_top is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;

        rs1_1      : in  std_logic_vector(2  downto 0);
        rs2_1      : in  std_logic_vector(2  downto 0);
        rd_1       : in  std_logic_vector(2  downto 0);
        imm1       : in  std_logic_vector(15 downto 0);
        alu1       : in  std_logic_vector(4  downto 0);
        pc1        : in  std_logic_vector(15 downto 0);

        rs1_2      : in  std_logic_vector(2  downto 0);
        rs2_2      : in  std_logic_vector(2  downto 0);
        rd_2       : in  std_logic_vector(2  downto 0);
        imm2       : in  std_logic_vector(15 downto 0);
        alu2       : in  std_logic_vector(4  downto 0);
        pc2        : in  std_logic_vector(15 downto 0);

        busy1_rob       : out std_logic;
        pc1_rob         : out std_logic_vector(15 downto 0);
        rd1_rob         : out std_logic_vector(2  downto 0);
        rd1_tag_rob     : out std_logic_vector(3  downto 0);
        flag1_rob       : out std_logic_vector(7  downto 0);
        flag1_tag_rob   : out std_logic_vector(3  downto 0);
        waddr1_rob_disp : out std_logic_vector(3  downto 0);

        busy2_rob       : out std_logic;
        pc2_rob         : out std_logic_vector(15 downto 0);
        rd2_rob         : out std_logic_vector(2  downto 0);
        rd2_tag_rob     : out std_logic_vector(3  downto 0);
        flag2_rob       : out std_logic_vector(7  downto 0);
        flag2_tag_rob   : out std_logic_vector(3  downto 0);
        waddr2_rob_disp : out std_logic_vector(3  downto 0);

        issue_data1  : out std_logic_vector(97 downto 0);
        issue_data2  : out std_logic_vector(97 downto 0);
        issue_valid1 : out std_logic;
        issue_valid2 : out std_logic;

        alu_out_1    : in  std_logic_vector(15 downto 0);
        alu_out_2    : in  std_logic_vector(15 downto 0);
        instr_tag_1  : in  std_logic_vector(3  downto 0);
        instr_tag_2  : in  std_logic_vector(3  downto 0);
        data_valid_1 : in  std_logic;
        data_valid_2 : in  std_logic;

        AR_dest_1    : in  std_logic_vector(2  downto 0);
        AR_dest_2    : in  std_logic_vector(2  downto 0);
        RR_1         : in  std_logic_vector(15 downto 0);
        RR_2         : in  std_logic_vector(15 downto 0);
        commit_1     : in  std_logic;
        commit_2     : in  std_logic;

        allow_fetch  : out std_logic;

        cfb_flag1    : in  std_logic_vector(7  downto 0);
        cfb_tag1     : in  std_logic_vector(3  downto 0);
        cfb_valid1   : in  std_logic;
        cfb_flag2    : in  std_logic_vector(7  downto 0);
        cfb_tag2     : in  std_logic_vector(3  downto 0);
        cfb_valid2   : in  std_logic;
        cfb_flag3    : in  std_logic_vector(7  downto 0);
        cfb_tag3     : in  std_logic_vector(3  downto 0);
        cfb_valid3   : in  std_logic
    );
end entity dispatch_top;

architecture rtl of dispatch_top is

    type arf_array     is array (0 to 7)  of std_logic_vector(20 downto 0);
    type rrf_array     is array (0 to 15) of std_logic_vector(17 downto 0);
    type rs_array      is array (0 to 15) of std_logic_vector(97 downto 0);
    type rrf_flag_array is array (0 to 15) of std_logic_vector(9  downto 0);

    signal arf      : arf_array;
    signal rrf      : rrf_array;
    signal RS       : rs_array;
    signal flag_reg : std_logic_vector(12 downto 0);
    signal rrf_flag : rrf_flag_array;

    signal rob_tail : std_logic_vector(3 downto 0);

    signal allow_fetch_r  : std_logic;
    signal issue_valid1_r : std_logic;
    signal issue_valid2_r : std_logic;
    signal issue_data1_r  : std_logic_vector(97 downto 0);
    signal issue_data2_r  : std_logic_vector(97 downto 0);

    signal busy1_rob_r       : std_logic;
    signal pc1_rob_r         : std_logic_vector(15 downto 0);
    signal rd1_rob_r         : std_logic_vector(2  downto 0);
    signal rd1_tag_rob_r     : std_logic_vector(3  downto 0);
    signal flag1_rob_r       : std_logic_vector(7  downto 0);
    signal flag1_tag_rob_r   : std_logic_vector(3  downto 0);
    signal waddr1_rob_disp_r : std_logic_vector(3  downto 0);

    signal busy2_rob_r       : std_logic;
    signal pc2_rob_r         : std_logic_vector(15 downto 0);
    signal rd2_rob_r         : std_logic_vector(2  downto 0);
    signal rd2_tag_rob_r     : std_logic_vector(3  downto 0);
    signal flag2_rob_r       : std_logic_vector(7  downto 0);
    signal flag2_tag_rob_r   : std_logic_vector(3  downto 0);
    signal waddr2_rob_disp_r : std_logic_vector(3  downto 0);

    signal prev_tag1_r : std_logic_vector(3 downto 0);
    signal prev_tag2_r : std_logic_vector(3 downto 0);

begin

    allow_fetch  <= allow_fetch_r;
    issue_valid1 <= issue_valid1_r;
    issue_valid2 <= issue_valid2_r;
    issue_data1  <= issue_data1_r;
    issue_data2  <= issue_data2_r;

    busy1_rob       <= busy1_rob_r;
    pc1_rob         <= pc1_rob_r;
    rd1_rob         <= rd1_rob_r;
    rd1_tag_rob     <= rd1_tag_rob_r;
    flag1_rob       <= flag1_rob_r;
    flag1_tag_rob   <= flag1_tag_rob_r;
    waddr1_rob_disp <= waddr1_rob_disp_r;

    busy2_rob       <= busy2_rob_r;
    pc2_rob         <= pc2_rob_r;
    rd2_rob         <= rd2_rob_r;
    rd2_tag_rob     <= rd2_tag_rob_r;
    flag2_rob       <= flag2_rob_r;
    flag2_tag_rob   <= flag2_tag_rob_r;
    waddr2_rob_disp <= waddr2_rob_disp_r;

    process(clk)
        variable free_tag1   : std_logic_vector(3 downto 0);
        variable free_tag2   : std_logic_vector(3 downto 0);
        variable prev_tag1   : std_logic_vector(3 downto 0);
        variable prev_tag2   : std_logic_vector(3 downto 0);
        variable found1      : std_logic;
        variable found2      : std_logic;
        variable rs_ptr1     : integer range 0 to 15;
        variable rs_ptr2     : integer range 0 to 15;
        variable rs_found1   : std_logic;
        variable rs_found2   : std_logic;
        variable op1_1       : std_logic_vector(15 downto 0);
        variable op2_1       : std_logic_vector(15 downto 0);
        variable op1_2       : std_logic_vector(15 downto 0);
        variable op2_2       : std_logic_vector(15 downto 0);
        variable flag_1      : std_logic_vector(7  downto 0);
        variable flag_2      : std_logic_vector(7  downto 0);
        variable v1_1        : std_logic;
        variable v2_1        : std_logic;
        variable flag_valid1 : std_logic;
        variable v1_2        : std_logic;
        variable v2_2        : std_logic;
        variable flag_valid2 : std_logic;
        variable tag1_1      : std_logic_vector(3 downto 0);
        variable tag2_1      : std_logic_vector(3 downto 0);
        variable flag_tag1   : std_logic_vector(3 downto 0);
        variable tag1_2      : std_logic_vector(3 downto 0);
        variable tag2_2      : std_logic_vector(3 downto 0);
        variable flag_tag2   : std_logic_vector(3 downto 0);
        variable ready1      : std_logic;
        variable ready2      : std_logic;
        variable rs_full     : std_logic;
        variable adc_adz1    : std_logic;
        variable adc_adz2    : std_logic;
        variable arf_dest1_tag : std_logic_vector(3 downto 0);
        variable arf_dest2_tag : std_logic_vector(3 downto 0);
    begin
        if rising_edge(clk) then

            if reset = '1' then

                arf(0) <= '0' & x"0000" & x"0";
                arf(1) <= '0' & x"0001" & x"0";
                arf(2) <= '0' & x"0002" & x"0";
                arf(3) <= '0' & x"0003" & x"0";
                arf(4) <= '0' & x"0004" & x"0";
                arf(5) <= '0' & x"0005" & x"0";
                arf(6) <= '0' & x"0006" & x"0";
                arf(7) <= '0' & x"0007" & x"0";

                for i in 0 to 15 loop
                    rrf(i)      <= (others => '0');
                    RS(i)       <= (others => '0');
                    rrf_flag(i) <= (others => '0');
                end loop;

                flag_reg    <= (others => '0');
                rob_tail    <= (others => '0');
                allow_fetch_r <= '1';

                prev_tag1_r <= (others => '0');
                prev_tag2_r <= (others => '0');

            elsif (pc1 /= pc2) and (allow_fetch_r = '1') then

                rs_full := '1';
                for i in 0 to 15 loop
                    if RS(i)(97) = '0' then
                        rs_full := '0';
                    end if;
                end loop;

                if rs_full = '1' then
                    allow_fetch_r <= '0';
                else
                    allow_fetch_r <= '1';

                    if data_valid_1 = '1' then

                        rrf(to_integer(unsigned(instr_tag_1)))(16 downto 1) <= alu_out_1;
                        rrf(to_integer(unsigned(instr_tag_1)))(0)            <= '1';

                        for i in 0 to 15 loop

                            if (RS(i)(58) = '0') and (RS(i)(56 downto 53) = instr_tag_1) then
                                RS(i)(90 downto 75) <= alu_out_1;
                                RS(i)(58)           <= '1';
                            end if;

                            if (RS(i)(57) = '0') and (RS(i)(52 downto 49) = instr_tag_1) then
                                RS(i)(74 downto 59) <= alu_out_1;
                                RS(i)(57)           <= '1';
                            end if;

                            if (RS(i)(0) = '0') and (RS(i)(4 downto 1) = instr_tag_1) then
                                RS(i)(12 downto 5) <= cfb_flag1;
                                RS(i)(0)           <= '1';
                            end if;

                            if (
                                (RS(i)(58) = '1' or RS(i)(56 downto 53) = instr_tag_1)
                                and
                                (RS(i)(57) = '1' or RS(i)(52 downto 49) = instr_tag_1)
                                and
                                (RS(i)(0) = '1'  or RS(i)(4 downto 1)  = instr_tag_1)
                               ) then
                                RS(i)(96) <= '1';
                            end if;

                        end loop;

                    end if;

                    if data_valid_2 = '1' then

                        rrf(to_integer(unsigned(instr_tag_2)))(16 downto 1) <= alu_out_2;
                        rrf(to_integer(unsigned(instr_tag_2)))(0)            <= '1';

                        for i in 0 to 15 loop

                            if (RS(i)(58) = '0') and (RS(i)(56 downto 53) = instr_tag_2) then
                                RS(i)(90 downto 75) <= alu_out_2;
                                RS(i)(58)           <= '1';
                            end if;

                            if (RS(i)(57) = '0') and (RS(i)(52 downto 49) = instr_tag_2) then
                                RS(i)(74 downto 59) <= alu_out_2;
                                RS(i)(57)           <= '1';
                            end if;

                            if (RS(i)(0) = '0') and (RS(i)(4 downto 1) = instr_tag_2) then
                                RS(i)(12 downto 5) <= cfb_flag2;
                                RS(i)(0)           <= '1';
                            end if;

                            if (
                                (RS(i)(58) = '1' or RS(i)(56 downto 53) = instr_tag_2)
                                and
                                (RS(i)(57) = '1' or RS(i)(52 downto 49) = instr_tag_2)
                                and
                                (RS(i)(0) = '1'  or RS(i)(4 downto 1)  = instr_tag_2)
                               ) then
                                RS(i)(96) <= '1';
                            end if;

                        end loop;

                    end if;

                    if cfb_valid1 = '1' then

                        rrf_flag(to_integer(unsigned(cfb_tag1)))(8 downto 1) <= cfb_flag1;
                        rrf_flag(to_integer(unsigned(cfb_tag1)))(0)           <= '1';

                        for i in 0 to 15 loop

                            if (RS(i)(0) = '0') and (RS(i)(4 downto 1) = cfb_tag1) then
                                RS(i)(12 downto 5) <= cfb_flag1;
                                RS(i)(0)           <= '1';
                            end if;

                            if (RS(i)(58) = '1') and (RS(i)(57) = '1') and
                               (RS(i)(0) = '1' or RS(i)(4 downto 1) = cfb_tag1) then
                                RS(i)(96) <= '1';
                            end if;

                        end loop;

                    end if;

                    if cfb_valid2 = '1' then

                        rrf_flag(to_integer(unsigned(cfb_tag2)))(8 downto 1) <= cfb_flag2;
                        rrf_flag(to_integer(unsigned(cfb_tag2)))(0)           <= '1';

                        for i in 0 to 15 loop

                            if (RS(i)(0) = '0') and (RS(i)(4 downto 1) = cfb_tag2) then
                                RS(i)(12 downto 5) <= cfb_flag2;
                                RS(i)(0)           <= '1';
                            end if;

                            if (RS(i)(58) = '1') and (RS(i)(57) = '1') and
                               (RS(i)(0) = '1' or RS(i)(4 downto 1) = cfb_tag2) then
                                RS(i)(96) <= '1';
                            end if;

                        end loop;

                    end if;

                    if cfb_valid3 = '1' then

                        rrf_flag(to_integer(unsigned(cfb_tag3)))(8 downto 1) <= cfb_flag3;
                        rrf_flag(to_integer(unsigned(cfb_tag3)))(0)           <= '1';

                        for i in 0 to 15 loop

                            if (RS(i)(0) = '0') and (RS(i)(4 downto 1) = cfb_tag3) then
                                RS(i)(12 downto 5) <= cfb_flag3;
                                RS(i)(0)           <= '1';
                            end if;

                            if (RS(i)(58) = '1') and (RS(i)(57) = '1') and
                               (RS(i)(0) = '1' or RS(i)(4 downto 1) = cfb_tag3) then
                                RS(i)(96) <= '1';
                            end if;

                        end loop;

                    end if;

                    if commit_1 = '1' then
                        arf_dest1_tag := arf(to_integer(unsigned(AR_dest_1)))(3 downto 0);

                        arf(to_integer(unsigned(AR_dest_1)))(20)           <= '0';
                        arf(to_integer(unsigned(AR_dest_1)))(19 downto 4)  <= RR_1;
                        arf(to_integer(unsigned(AR_dest_1)))(3  downto 0)  <= (others => '0');

                        rrf(to_integer(unsigned(arf_dest1_tag)))(17) <= '0';
                        rrf(to_integer(unsigned(arf_dest1_tag)))(0)  <= '0';

                        if flag_reg(3 downto 0) = arf_dest1_tag then
                            flag_reg(12)          <= '0';
                            flag_reg(11 downto 4) <= rrf_flag(to_integer(unsigned(RR_1(3 downto 0))))(8 downto 1);
                            flag_reg(3  downto 0) <= (others => '0');
                        end if;
                    end if;

                    if commit_2 = '1' then
                        arf_dest2_tag := arf(to_integer(unsigned(AR_dest_2)))(3 downto 0);

                        arf(to_integer(unsigned(AR_dest_2)))(20)           <= '0';
                        arf(to_integer(unsigned(AR_dest_2)))(19 downto 4)  <= RR_2;
                        arf(to_integer(unsigned(AR_dest_2)))(3  downto 0)  <= (others => '0');

                        rrf(to_integer(unsigned(arf_dest2_tag)))(17) <= '0';
                        rrf(to_integer(unsigned(arf_dest2_tag)))(0)  <= '0';

                        if flag_reg(3 downto 0) = arf_dest2_tag then
                            flag_reg(12)          <= '0';
                            flag_reg(11 downto 4) <= rrf_flag(to_integer(unsigned(RR_2(3 downto 0))))(8 downto 1);
                            flag_reg(3  downto 0) <= (others => '0');
                        end if;
                    end if;

                    found1    := '0';
                    free_tag1 := (others => '0');
                    for i in 1 to 15 loop
                        if (rrf(i)(17) = '0') and (found1 = '0') then
                            free_tag1 := std_logic_vector(to_unsigned(i, 4));
                            found1    := '1';
                        end if;
                    end loop;

                    found2    := '0';
                    free_tag2 := (others => '0');
                    for i in 1 to 15 loop
                        if (rrf(i)(17) = '0') and
                           (std_logic_vector(to_unsigned(i, 4)) /= free_tag1) and
                           (found2 = '0') then
                            free_tag2 := std_logic_vector(to_unsigned(i, 4));
                            found2    := '1';
                        end if;
                    end loop;

                    rs_found1 := '0';
                    rs_ptr1   := 0;
                    for i in 0 to 15 loop
                        if (RS(i)(97) = '0') and (rs_found1 = '0') then
                            rs_ptr1   := i;
                            rs_found1 := '1';
                        end if;
                    end loop;

                    rs_found2 := '0';
                    rs_ptr2   := 0;
                    for i in 0 to 15 loop
                        if (RS(i)(97) = '0') and (i /= rs_ptr1) and (rs_found2 = '0') then
                            rs_ptr2   := i;
                            rs_found2 := '1';
                        end if;
                    end loop;

                    if arf(to_integer(unsigned(rs1_1)))(20) = '0' then
                        v1_1   := '1';
                        op1_1  := arf(to_integer(unsigned(rs1_1)))(19 downto 4);
                        tag1_1 := (others => '0');
                    else
                        v1_1   := '0';
                        op1_1  := (others => '0');
                        tag1_1 := arf(to_integer(unsigned(rs1_1)))(3 downto 0);
                    end if;

                    if arf(to_integer(unsigned(rs2_1)))(20) = '0' then
                        v2_1   := '1';
                        op2_1  := arf(to_integer(unsigned(rs2_1)))(19 downto 4);
                        tag2_1 := (others => '0');
                    else
                        v2_1   := '0';
                        op2_1  := (others => '0');
                        tag2_1 := arf(to_integer(unsigned(rs2_1)))(3 downto 0);
                    end if;

                    if rd_1 /= "000" then
                        arf(to_integer(unsigned(rd_1)))(20)          <= '1';
                        arf(to_integer(unsigned(rd_1)))(3  downto 0) <= free_tag1;
                        rrf(to_integer(unsigned(free_tag1)))(17)     <= '1';
                        rrf(to_integer(unsigned(free_tag1)))(0)      <= '0';
                    end if;

                    prev_tag1 := free_tag1;
                    prev_tag2 := free_tag2;
                    prev_tag1_r <= free_tag1;
                    prev_tag2_r <= free_tag2;

                    adc_adz1 := '0';
                    if (alu1 = "01000") or (alu1 = "01001") then
                        adc_adz1 := '1';
                    end if;

                    if adc_adz1 = '1' then
                        flag_valid1 := '0';
                        flag_1      := (others => '0');
                        flag_tag1   := prev_tag1_r;
                    else
                        flag_valid1 := '1';
                        flag_1      := (others => '0');
                        flag_tag1   := (others => '0');
                    end if;

                    if (rs1_2 = rd_1) and (rd_1 /= "000") then
                        v1_2   := '0';
                        op1_2  := (others => '0');
                        tag1_2 := free_tag1;
                    elsif arf(to_integer(unsigned(rs1_2)))(20) = '0' then
                        v1_2   := '1';
                        op1_2  := arf(to_integer(unsigned(rs1_2)))(19 downto 4);
                        tag1_2 := (others => '0');
                    else
                        v1_2   := '0';
                        op1_2  := (others => '0');
                        tag1_2 := arf(to_integer(unsigned(rs1_2)))(3 downto 0);
                    end if;

                    if (rs2_2 = rd_1) and (rd_1 /= "000") then
                        v2_2   := '0';
                        op2_2  := (others => '0');
                        tag2_2 := free_tag1;
                    elsif arf(to_integer(unsigned(rs2_2)))(20) = '0' then
                        v2_2   := '1';
                        op2_2  := arf(to_integer(unsigned(rs2_2)))(19 downto 4);
                        tag2_2 := (others => '0');
                    else
                        v2_2   := '0';
                        op2_2  := (others => '0');
                        tag2_2 := arf(to_integer(unsigned(rs2_2)))(3 downto 0);
                    end if;

                    if rd_2 /= "000" then
                        arf(to_integer(unsigned(rd_2)))(20)          <= '1';
                        arf(to_integer(unsigned(rd_2)))(3  downto 0) <= free_tag2;
                        rrf(to_integer(unsigned(free_tag2)))(17)     <= '1';
                        rrf(to_integer(unsigned(free_tag2)))(0)      <= '0';
                    end if;

                    if (alu2 = "00001") or (alu2 = "00010") or (alu2 = "00011") or
                       (alu2 = "00100") or (alu2 = "00101") or (alu2 = "00110") or
                       (alu2 = "00111") or (alu2 = "01010") or (alu2 = "01011") or
                       (alu2 = "01100") or (alu2 = "01101") or (alu2 = "01110") then

                        flag_valid2     := '0';
                        flag_tag2       := free_tag1;
                        flag_2          := (others => '0');
                        flag_reg(12)    <= '1';
                        flag_reg(3 downto 0) <= free_tag1;

                    else

                        if flag_reg(12) = '0' then
                            flag_valid2 := '1';
                            flag_2      := flag_reg(11 downto 4);
                            flag_tag2   := (others => '0');
                        else
                            flag_valid2 := '1';
                            flag_2      := (others => '0');
                            flag_tag2   := flag_reg(3 downto 0);
                        end if;

                    end if;

                    ready1 := v1_1 and v2_1 and flag_valid1;
                    ready2 := v1_2 and v2_2 and flag_valid2;

                    RS(rs_ptr1)(97)           <= '1';
                    RS(rs_ptr1)(96)           <= ready1;
                    RS(rs_ptr1)(95 downto 91) <= alu1;
                    RS(rs_ptr1)(90 downto 75) <= op1_1;
                    RS(rs_ptr1)(74 downto 59) <= op2_1;
                    RS(rs_ptr1)(58)           <= v1_1;
                    RS(rs_ptr1)(57)           <= v2_1;
                    RS(rs_ptr1)(56 downto 53) <= tag1_1;
                    RS(rs_ptr1)(52 downto 49) <= tag2_1;
                    RS(rs_ptr1)(48 downto 45) <= free_tag1;
                    RS(rs_ptr1)(44 downto 29) <= imm1;
                    RS(rs_ptr1)(28 downto 13) <= pc1;
                    RS(rs_ptr1)(12 downto 5)  <= flag_1;
                    RS(rs_ptr1)(4  downto 1)  <= flag_tag1;
                    RS(rs_ptr1)(0)            <= flag_valid1;

                    RS(rs_ptr2)(97)           <= '1';
                    RS(rs_ptr2)(96)           <= ready2;
                    RS(rs_ptr2)(95 downto 91) <= alu2;
                    RS(rs_ptr2)(90 downto 75) <= op1_2;
                    RS(rs_ptr2)(74 downto 59) <= op2_2;
                    RS(rs_ptr2)(58)           <= v1_2;
                    RS(rs_ptr2)(57)           <= v2_2;
                    RS(rs_ptr2)(56 downto 53) <= tag1_2;
                    RS(rs_ptr2)(52 downto 49) <= tag2_2;
                    RS(rs_ptr2)(48 downto 45) <= free_tag2;
                    RS(rs_ptr2)(44 downto 29) <= imm2;
                    RS(rs_ptr2)(28 downto 13) <= pc2;
                    RS(rs_ptr2)(12 downto 5)  <= flag_2;
                    RS(rs_ptr2)(4  downto 1)  <= flag_tag2;
                    RS(rs_ptr2)(0)            <= flag_valid2;

                    busy1_rob_r       <= '1';
                    pc1_rob_r         <= pc1;
                    rd1_rob_r         <= rd_1;
                    rd1_tag_rob_r     <= free_tag1;
                    flag1_rob_r       <= flag_1;
                    flag1_tag_rob_r   <= flag_tag1;
                    waddr1_rob_disp_r <= rob_tail;

                    busy2_rob_r       <= '1';
                    pc2_rob_r         <= pc2;
                    rd2_rob_r         <= rd_2;
                    rd2_tag_rob_r     <= free_tag2;
                    flag2_rob_r       <= flag_2;
                    flag2_tag_rob_r   <= flag_tag2;
                    waddr2_rob_disp_r <= std_logic_vector(unsigned(rob_tail) + 1);

                    rob_tail <= std_logic_vector(unsigned(rob_tail) + 2);

                end if;
            end if;
        end if;
    end process;

    process(clk)
        variable found_issue1 : std_logic;
        variable found_issue2 : std_logic;
        variable issue_ptr1   : integer range 0 to 15;
        variable issue_ptr2   : integer range 0 to 15;
    begin
        if rising_edge(clk) then

            if reset = '1' then

                issue_valid1_r <= '0';
                issue_valid2_r <= '0';
                issue_data1_r  <= (others => '0');
                issue_data2_r  <= (others => '0');

            else

                issue_valid1_r <= '0';
                issue_valid2_r <= '0';
                issue_data1_r  <= (others => '0');
                issue_data2_r  <= (others => '0');

                found_issue1 := '0';
                found_issue2 := '0';
                issue_ptr1   := 0;
                issue_ptr2   := 0;

                for j in 0 to 15 loop
                    if (RS(j)(97) = '1') and (RS(j)(96) = '1') and (found_issue1 = '0') then
                        issue_ptr1   := j;
                        found_issue1 := '1';
                        RS(j)(96)    <= '0';
                    end if;
                end loop;

                for j in 0 to 15 loop
                    if (RS(j)(97) = '1') and (RS(j)(96) = '1') and
                       (j /= issue_ptr1) and (found_issue2 = '0') then
                        issue_ptr2   := j;
                        found_issue2 := '1';
                        RS(j)(96)    <= '0';
                    end if;
                end loop;

                if found_issue1 = '1' then
                    issue_valid1_r          <= '1';
                    issue_data1_r           <= RS(issue_ptr1);
                    RS(issue_ptr1)(97)      <= '0';
                end if;

                if found_issue2 = '1' then
                    issue_valid2_r          <= '1';
                    issue_data2_r           <= RS(issue_ptr2);
                    RS(issue_ptr2)(97)      <= '0';
                end if;

            end if;
        end if;
    end process;

end architecture rtl;