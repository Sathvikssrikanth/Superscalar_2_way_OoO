library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity branch_predictor is
    port (
        clk             : in  std_logic;
        rst             : in  std_logic;

        -- Fetch stage
        pc              : in  std_logic_vector(15 downto 0);    -- Current fetch PC
        incr_pc         : in  std_logic_vector(15 downto 0);   

        -- Execute stage 
        branch_ex       : in  std_logic;                        --Says branch is in ex stage
        branch          : in  std_logic;                         
        pc_out          : in  std_logic_vector(15 downto 0);   
        pc_imm2        : in  std_logic_vector(15 downto 0);    
        alu1_b          : in  std_logic_vector(15 downto 0);    

        bp_pc           : out std_logic_vector(15 downto 0);    -- Next fetch PC: predicted target or sequential
        speculation_pc  : out std_logic_vector(15 downto 0);    -- Speculation for ROB (PC value)
        speculation     : out std_logic;                          -- Speculation for ROB (PC value)
        mispredicted    : out std_logic;                          
        mispredicted_nt : out std_logic;                          
        mispredicted_pc : out std_logic_vector(15 downto 0)     
    );
end entity branch_predictor;

architecture bp of branch_predictor is

    type hb     is array(0 to 15) of std_logic_vector(1 downto 0);
    type btaddr is array(0 to 15) of std_logic_vector(15 downto 0);
    type valid  is array(0 to 15) of std_logic;

    -- BTB Table Signals
    signal history_bit : hb     := (others => "01");              -- Initially = Weakly Not Taken
    signal bta         : btaddr := (others => (others => '0'));   -- Branch Target Address table
    signal bta_valid   : valid  := (others => '0');               -- Valid bit per BTB entry

    signal predict_taken       : std_logic;
    signal predict_target_addr : std_logic_vector(15 downto 0);

    signal predict_pipe     : std_logic_vector(2 downto 0);
    signal predict_taken_ex : std_logic;

    -- Speculation state registers
    signal speculation_reg    : std_logic;
    signal speculation_pc_reg : std_logic_vector(15 downto 0);

    signal mispredicted_i  : std_logic;
    signal mispredicted_nt_i : std_logic;

begin

    process(clk)
        variable ip_addr : integer range 0 to 15;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                history_bit <= (others => "01");
                bta_valid   <= (others => '0');
            elsif branch_ex = '1' then
                ip_addr := to_integer(unsigned(pc_out(4 downto 1)));
                bta(ip_addr)       <= pc_imm2;
                bta_valid(ip_addr) <= '1';

                if branch = '1' then
                    -- Actually Taken
                    case history_bit(ip_addr) is
                        when "00"   => history_bit(ip_addr) <= "01";
                        when "01"   => history_bit(ip_addr) <= "11";  
                        when "10"   => history_bit(ip_addr) <= "11";
                        when others => history_bit(ip_addr) <= "11";
                    end case;
                else
                    -- Actually Not Taken
                    case history_bit(ip_addr) is
                        when "11"   => history_bit(ip_addr) <= "10";
                        when "10"   => history_bit(ip_addr) <= "00";
                        when "01"   => history_bit(ip_addr) <= "00";
                        when others => history_bit(ip_addr) <= "00";
                    end case;
                end if;
            end if;
        end if;
    end process;

    process(pc, history_bit, bta, bta_valid)
        variable ip_addr : integer range 0 to 15;
    begin
        ip_addr := to_integer(unsigned(pc(4 downto 1)));
        if (history_bit(ip_addr)(1) = '1' and bta_valid(ip_addr) = '1') then   --If MSB of HB =1
            predict_taken       <= '1';
            predict_target_addr <= bta(ip_addr);
        else
            predict_taken       <= '0';
            predict_target_addr <= (others => '0');
        end if;
    end process;


    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                predict_pipe <= "000";
            else
                predict_pipe(0) <= predict_taken;
                predict_pipe(1) <= predict_pipe(0);
                predict_pipe(2) <= predict_pipe(1);
            end if;
        end if;
    end process;

    predict_taken_ex <= predict_pipe(2);   -- Prediction bit aligned to execute

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                speculation_reg    <= '0';
                speculation_pc_reg <= (others => '0');
            elsif branch_ex = '1' then
                speculation_reg <= '0';    --Clear when Branch Resolved
            elsif predict_taken = '1' then
                speculation_reg    <= '1';
                speculation_pc_reg <= pc;
            end if;
        end if;
    end process;

    mispredicted_i   <= branch_ex and (predict_taken_ex xor branch);
    mispredicted_nt_i <= branch_ex and predict_taken_ex and (not branch);  -- Predicted TAKEN, actually NOT TAKEN



    bp_pc <= predict_target_addr when predict_taken = '1' else incr_pc;
    speculation_pc <= speculation_pc_reg;
    speculation <= speculation_reg;

    -- Misprediction
    mispredicted    <= mispredicted_i;
    mispredicted_nt <= mispredicted_nt_i;

    -- PC of the mispredicted branch instruction 
    mispredicted_pc <= pc_out when mispredicted_i = '1' else (others => '0');

end architecture bp;