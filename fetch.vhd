-- ============================================================
-- fetch.vhd
-- Fetch Stage - Single-Cycle MIPS 32-bit Processor
--
-- UPDATED:
--   - Jump address now uses proper MIPS formula:
--     {PC+4[31:28], instr[25:0], "00"}
-- =========|MIPS|fetch:fetch_unit
--===================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fetch is
    port (
        clock           : in  std_logic;
        reset           : in  std_logic;
        branch_decision : in  std_logic;
        jump_decision   : in  std_logic;
        branch_addr     : in  std_logic_vector(31 downto 0);
        jump_addr       : in  std_logic_vector(31 downto 0);
        PC_out          : out std_logic_vector(31 downto 0);
        instruction     : out std_logic_vector(31 downto 0)
    );
end fetch;

architecture struct of fetch is

    type mem_array is array(0 to 15)
        of std_logic_vector(31 downto 0);

    signal InstructionMem : mem_array := (
        X"2001000A",
        X"20020014",
        X"00221820",
        X"10220001",
        X"08000006",
        X"00221822",
        X"AC030001",
        X"8C040001",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000"
    );

    signal PC       : std_logic_vector(31 downto 0) := (others => '0');
    signal PC_plus4 : std_logic_vector(31 downto 0);

    -- Internal signal to hold the current instruction for jump address calc
    signal instr_internal : std_logic_vector(31 downto 0);

begin

    -- PC + 4
    PC_plus4 <= std_logic_vector(unsigned(PC) + 4);

    -- Instruction fetch
    instr_internal <=
        InstructionMem(to_integer(unsigned(PC(5 downto 2))));

    instruction <= instr_internal;

    -- ============================================================
    -- PC Update Logic
    -- ============================================================
    process(clock, reset)
    begin
        if reset = '1' then
            PC <= (others => '0');
        elsif rising_edge(clock) then
            if jump_decision = '1' then
                -- Proper MIPS jump: {PC+4[31:28], instr[25:0], "00"}
                PC <= PC_plus4(31 downto 28) &
                      instr_internal(25 downto 0) &
                      "00";
            elsif branch_decision = '1' then
                PC <= branch_addr;
            else
                PC <= PC_plus4;
            end if;
        end if;
    end process;

    -- PC+4 output (used by execute for branch calculation)
    PC_out <= PC_plus4;

end struct;