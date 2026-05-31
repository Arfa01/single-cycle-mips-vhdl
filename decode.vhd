-- ============================================================
-- decode.vhd
-- Decode Stage for Single-Cycle MIPS Processor
--
-- UPDATED:
--   - Register field extraction corrected to proper MIPS bit positions
--       rs: instruction(25 downto 21)
--       rt: instruction(20 downto 16)
--       rd: instruction(15 downto 11)
--   - Expanded from 8 to 32 registers (5-bit addresses)
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity decode is
    port (
        instruction    : in  std_logic_vector(31 downto 0);

        register_data1 : in  std_logic_vector(31 downto 0);
        register_data2 : in  std_logic_vector(31 downto 0);

        -- UPDATED: 5-bit addresses for 32 registers
        rs_addr        : out std_logic_vector(4 downto 0);
        rt_addr        : out std_logic_vector(4 downto 0);
        rd_addr        : out std_logic_vector(4 downto 0);

        register_rs    : out std_logic_vector(31 downto 0);
        register_rt    : out std_logic_vector(31 downto 0);

        immediate      : out std_logic_vector(31 downto 0);
        jump_addr      : out std_logic_vector(31 downto 0)
    );
end decode;

architecture struct of decode is
begin

    -- ============================================================
    -- Correct MIPS register field extraction (5-bit, 32 registers)
    -- ============================================================
    rs_addr <= instruction(25 downto 21);
    rt_addr <= instruction(20 downto 16);
    rd_addr <= instruction(15 downto 11);

    -- ============================================================
    -- Register outputs (driven by writeback register file)
    -- ============================================================
    register_rs <= register_data1;
    register_rt <= register_data2;

    -- ============================================================
    -- Sign Extension
    -- ============================================================
    immediate <= std_logic_vector(
                     resize(
                         signed(instruction(15 downto 0)),
                         32
                     )
                 );

    -- ============================================================
    -- Jump Address (placeholder; fetch builds the real address)
    -- Passed through for reference; fetch uses its own formula
    -- ============================================================
    jump_addr <= (31 downto 26 => '0') &
                 instruction(25 downto 0);

end struct;