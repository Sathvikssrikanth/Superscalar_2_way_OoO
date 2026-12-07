library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity scheduler is
    port (
        -- Instruction 1 from RS
        instr_valid_1 : in  std_logic;
        opcode_1      : in  std_logic_vector(4  downto 0);
        oprA_1        : in  std_logic_vector(15 downto 0);
        oprB_1        : in  std_logic_vector(15 downto 0);
        dest_1        : in  std_logic_vector(3  downto 0);  
        imm_1         : in  std_logic_vector(15 downto 0);
        pc_1          : in  std_logic_vector(15 downto 0);
        flag_in_1     : in  std_logic_vector(7  downto 0);
        --store_data_1  : in  std_logic_vector(15 downto 0);  

        -- Instruction 2 from RS
        instr_valid_2 : in  std_logic;
        opcode_2      : in  std_logic_vector(4  downto 0);
        oprA_2        : in  std_logic_vector(15 downto 0);
        oprB_2        : in  std_logic_vector(15 downto 0);
        dest_2        : in  std_logic_vector(3  downto 0);  
        imm_2         : in  std_logic_vector(15 downto 0);
        pc_2          : in  std_logic_vector(15 downto 0);
        flag_in_2     : in  std_logic_vector(7  downto 0);
        --store_data_2  : in  std_logic_vector(15 downto 0);  

        -- ALU1 (AL + Branch/Jump)
        alu1_a          : out std_logic_vector(15 downto 0);
        alu1_b          : out std_logic_vector(15 downto 0);
        imm1            : out std_logic_vector(15 downto 0);
        flag1_in        : out std_logic_vector(7  downto 0);
        alu_control_1   : out std_logic_vector(4  downto 0);
        instr_tag_1     : out std_logic_vector(3  downto 0);  
        pc_instr        : out std_logic_vector(15 downto 0);
        branch_ex       : out std_logic;                      --Sent to branch predictor to tell branch is in Execute stage 

        -- ALU2 (AL only)
        alu2_a          : out std_logic_vector(15 downto 0);
        alu2_b          : out std_logic_vector(15 downto 0);
        imm2            : out std_logic_vector(15 downto 0);
        flag2_in        : out std_logic_vector(7  downto 0);
        alu_control_2   : out std_logic_vector(4  downto 0);
        instr_tag_2     : out std_logic_vector(3  downto 0);  

        -- ALU3 outputs  (Load/Store)
        alu3_a          : out std_logic_vector(15 downto 0);
        alu3_b          : out std_logic_vector(15 downto 0);
        imm3            : out std_logic_vector(15 downto 0);
        flag3_in        : out std_logic_vector(7  downto 0);
        alu_control_3   : out std_logic_vector(4  downto 0);
        instr_tag_3     : out std_logic_vector(3  downto 0);  
        --store_data_3    : out std_logic_vector(15 downto 0);  

        stall_out       : out std_logic
    );
end entity scheduler;

architecture issue of scheduler is

    function is_ls (op : std_logic_vector(4 downto 0)) return boolean is
        variable v : integer;
    begin
        v := to_integer(unsigned(op));
        return (v >= 16 and v <= 21);
    end function;

    function is_branch (op : std_logic_vector(4 downto 0)) return boolean is
        variable v : integer;
    begin
        v := to_integer(unsigned(op));
        return (v >= 22 and v <= 27);
    end function;

    function is_al (op : std_logic_vector(4 downto 0)) return boolean is
        variable v : integer;
    begin
        v := to_integer(unsigned(op));
        return (v <= 15);
    end function;

begin

    process(
        instr_valid_1, opcode_1, oprA_1, oprB_1, dest_1, imm_1, pc_1, flag_in_1,
        instr_valid_2, opcode_2, oprA_2, oprB_2, dest_2, imm_2, pc_2, flag_in_2
    )
    begin
        -- Defaults
        alu1_a        <= (others => '0');
        alu1_b        <= (others => '0');
        imm1          <= (others => '0');
        flag1_in      <= (others => '0');
        alu_control_1 <= (others => '0');
        instr_tag_1   <= (others => '0');
        pc_instr      <= (others => '0');
        branch_ex     <= '0';

        alu2_a        <= (others => '0');
        alu2_b        <= (others => '0');
        imm2         <= (others => '0');
        flag2_in      <= (others => '0');
        alu_control_2 <= (others => '0');
        instr_tag_2   <= (others => '0');

        alu3_a        <= (others => '0');
        alu3_b        <= (others => '0');
        imm3          <= (others => '0');
        flag3_in      <= (others => '0');
        alu_control_3 <= (others => '0');
        instr_tag_3   <= (others => '0');
        --store_data_3  <= (others => '0');

        stall_out <= '0';

        if instr_valid_1 = '1' and instr_valid_2 = '1' then

            if is_al(opcode_1) and is_al(opcode_2) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                branch_ex     <= '0';

                alu2_a <= oprA_2; 
                alu2_b <= oprB_2; 
                imm2 <= imm_2;
                flag2_in <= flag_in_2; 
                alu_control_2 <= opcode_2;
                instr_tag_2 <= dest_2;

            elsif is_al(opcode_1) and is_branch(opcode_2) then
                alu1_a <= oprA_2; 
                alu1_b <= oprB_2; 
                imm1 <= imm_2;
                flag1_in <= flag_in_2; 
                alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; 
                pc_instr <= pc_2;
                

                alu2_a <= oprA_1; 
                alu2_b <= oprB_1; 
                imm2 <= imm_1;
                flag2_in <= flag_in_1; 
                alu_control_2 <= opcode_1;
                instr_tag_2 <= dest_1;
                branch_ex     <= '1';

            elsif is_branch(opcode_1) and is_al(opcode_2) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                branch_ex     <= '1';

                alu2_a <= oprA_2; 
                alu2_b <= oprB_2; 
                imm2 <= imm_2;
                flag2_in <= flag_in_2; 
                alu_control_2 <= opcode_2;
                instr_tag_2 <= dest_2;

            elsif is_branch(opcode_1) and is_branch(opcode_2) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                stall_out <= '1';
                branch_ex     <= '1';

            elsif is_al(opcode_1) and is_ls(opcode_2) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                branch_ex     <= '0';

                alu3_a <= oprA_2; 
                alu3_b <= oprB_2; 
                imm3 <= imm_2;
                flag3_in <= flag_in_2; 
                alu_control_3 <= opcode_2;
                instr_tag_3 <= dest_2; 
                --store_data_3 <= store_data_2;

            elsif is_ls(opcode_1) and is_al(opcode_2) then
                alu3_a <= oprA_1; 
                alu3_b <= oprB_1; 
                imm3 <= imm_1;
                flag3_in <= flag_in_1; 
                alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1; 
                --store_data_3 <= store_data_1;
                branch_ex     <= '0';

                alu1_a <= oprA_2; 
                alu1_b <= oprB_2; 
                imm1 <= imm_2;
                flag1_in <= flag_in_2; 
                alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; 
                pc_instr <= pc_2;

            elsif is_ls(opcode_1) and is_branch(opcode_2) then
                alu3_a <= oprA_1; 
                alu3_b <= oprB_1; 
                imm3 <= imm_1;
                flag3_in <= flag_in_1; 
                alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1; 
                --store_data_3 <= store_data_1;

                alu1_a <= oprA_2; 
                alu1_b <= oprB_2; 
                imm1 <= imm_2;
                flag1_in <= flag_in_2; 
                alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; 
                pc_instr <= pc_2;
                branch_ex     <= '1';

            elsif is_branch(opcode_1) and is_ls(opcode_2) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                branch_ex     <= '1';

                alu3_a <= oprA_2; 
                alu3_b <= oprB_2; 
                imm3 <= imm_2;
                flag3_in <= flag_in_2; 
                alu_control_3 <= opcode_2;
                instr_tag_3 <= dest_2; 
                --store_data_3 <= store_data_2;

            elsif is_ls(opcode_1) and is_ls(opcode_2) then
                alu3_a <= oprA_1; 
                alu3_b <= oprB_1; 
                imm3 <= imm_1;
                flag3_in <= flag_in_1; 
                alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1;
                -- store_data_3 <= store_data_1;
                stall_out <= '1';
                branch_ex     <= '0';
            end if;

        elsif instr_valid_1 = '1' and instr_valid_2 = '0' then

            if is_al(opcode_1) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                branch_ex     <= '0';

            elsif is_branch(opcode_1) then
                alu1_a <= oprA_1; 
                alu1_b <= oprB_1; 
                imm1 <= imm_1;
                flag1_in <= flag_in_1; 
                alu_control_1 <= opcode_1;
                instr_tag_1 <= dest_1; 
                pc_instr <= pc_1;
                branch_ex     <= '1';

            elsif is_ls(opcode_1) then
                alu3_a <= oprA_1; 
                alu3_b <= oprB_1; 
                imm3 <= imm_1;
                flag3_in <= flag_in_1; 
                alu_control_3 <= opcode_1;
                instr_tag_3 <= dest_1; 
                --store_data_3 <= store_data_1;
                branch_ex     <= '0';
            end if;


        -- Only instr_2 valid
        elsif instr_valid_1 = '0' and instr_valid_2 = '1' then

            if is_al(opcode_2) then
                alu1_a <= oprA_2; 
                alu1_b <= oprB_2;
                imm1 <= imm_2;
                flag1_in <= flag_in_2; 
                alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; 
                pc_instr <= pc_2;
                branch_ex     <= '0';
                
            elsif is_branch(opcode_2) then
                alu1_a <= oprA_2; 
                alu1_b <= oprB_2;
                imm1 <= imm_2;
                flag1_in <= flag_in_2; 
                alu_control_1 <= opcode_2;
                instr_tag_1 <= dest_2; 
                pc_instr <= pc_2;
                branch_ex     <= '1';
                
            elsif is_ls(opcode_2) then
                alu3_a <= oprA_2; 
                alu3_b <= oprB_2; 
                imm3 <= imm_2;
                flag3_in <= flag_in_2; 
                alu_control_3 <= opcode_2;
                instr_tag_3 <= dest_2;
                -- store_data_3 <= store_data_2;
                branch_ex     <= '0';
            end if;

        end if;

    end process;

end architecture issue;
