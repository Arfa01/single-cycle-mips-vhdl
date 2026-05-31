-- ============================================================
-- MIPS_tb.vhd
-- Testbench for Single-Cycle MIPS Processor
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MIPS_tb is
end MIPS_tb;

architecture behavior of MIPS_tb is

    -- ============================================================
    -- COMPONENT DECLARATION
    -- ============================================================

    component MIPS
        port (
            clock           : in  std_logic;
            reset           : in  std_logic;

            PC_out_tb       : out std_logic_vector(31 downto 0);
            instruction_tb  : out std_logic_vector(31 downto 0);
            register_rs_tb  : out std_logic_vector(31 downto 0);
            register_rt_tb  : out std_logic_vector(31 downto 0);
            immediate_tb    : out std_logic_vector(31 downto 0);
            alu_result_tb   : out std_logic_vector(31 downto 0);
            read_data_tb    : out std_logic_vector(31 downto 0);
            branch_addr_tb  : out std_logic_vector(31 downto 0);

            branch_dec_tb   : out std_logic;
            jump_dec_tb     : out std_logic;

            RegWrite_tb     : out std_logic;
            MemRead_tb      : out std_logic;
            MemWrite_tb     : out std_logic;

            ALUOp_tb        : out std_logic_vector(1 downto 0)
        );
    end component;

    -- ============================================================
    -- SIGNALS
    -- ============================================================

    signal clock           : std_logic := '0';
    signal reset           : std_logic := '0';

    signal PC_out_tb       : std_logic_vector(31 downto 0);
    signal instruction_tb  : std_logic_vector(31 downto 0);
    signal register_rs_tb  : std_logic_vector(31 downto 0);
    signal register_rt_tb  : std_logic_vector(31 downto 0);
    signal immediate_tb    : std_logic_vector(31 downto 0);
    signal alu_result_tb   : std_logic_vector(31 downto 0);
    signal read_data_tb    : std_logic_vector(31 downto 0);
    signal branch_addr_tb  : std_logic_vector(31 downto 0);

    signal branch_dec_tb   : std_logic;
    signal jump_dec_tb     : std_logic;

    signal RegWrite_tb     : std_logic;
    signal MemRead_tb      : std_logic;
    signal MemWrite_tb     : std_logic;

    signal ALUOp_tb        : std_logic_vector(1 downto 0);

begin

    -- ============================================================
    -- UNIT UNDER TEST (UUT)
    -- ============================================================

    uut: MIPS
        port map (
            clock           => clock,
            reset           => reset,

            PC_out_tb       => PC_out_tb,
            instruction_tb  => instruction_tb,
            register_rs_tb  => register_rs_tb,
            register_rt_tb  => register_rt_tb,
            immediate_tb    => immediate_tb,
            alu_result_tb   => alu_result_tb,
            read_data_tb    => read_data_tb,
            branch_addr_tb  => branch_addr_tb,

            branch_dec_tb   => branch_dec_tb,
            jump_dec_tb     => jump_dec_tb,

            RegWrite_tb     => RegWrite_tb,
            MemRead_tb      => MemRead_tb,
            MemWrite_tb     => MemWrite_tb,

            ALUOp_tb        => ALUOp_tb
        );

    -- ============================================================
    -- CLOCK PROCESS
    -- 10 ns clock period
    -- ============================================================

    clock_process : process
    begin
        while true loop

            clock <= '0';
            wait for 5 ns;

            clock <= '1';
            wait for 5 ns;

        end loop;
    end process;

    -- ============================================================
    -- RESET PROCESS
    -- ============================================================

    stimulus_process : process
    begin

        -- Apply reset
        reset <= '1';
        wait for 20 ns;

        -- Release reset
        reset <= '0';

        -- Run simulation long enough
        wait for 300 ns;

        -- Stop simulation
        wait;

    end process;

end behavior;