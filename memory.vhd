-- ============================================================
-- memory.vhd
-- Memory Stage
-- Single-Cycle MIPS 32-bit Processor
--
-- UPDATED:
--   - Fixed MIPS word addressing
--   - Uses memory_address(5 downto 2)
--     instead of (3 downto 0)
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory is
    port (
        clock          : in  std_logic;
        MemRead        : in  std_logic;
        MemWrite       : in  std_logic;
        memory_address : in  std_logic_vector(31 downto 0);
        write_data     : in  std_logic_vector(31 downto 0);
        read_data      : out std_logic_vector(31 downto 0)
    );
end memory;

architecture struct of memory is

    type mem_array is array (0 to 15)
        of std_logic_vector(31 downto 0);

    signal DataMem : mem_array := (
        X"00000000",
        X"00000001",
        X"00000002",
        X"00000003",
        X"00000004",
        X"00000005",
        X"00000006",
        X"00000007",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000",
        X"00000000"
    );

begin

    -- ============================================================
    -- ASYNCHRONOUS READ
    -- ============================================================
    process(memory_address, MemRead, DataMem)
    begin

        if MemRead = '1' then

            -- MIPS word-aligned addressing
            -- address bits [5:2]
            read_data <=
                DataMem(
                    to_integer(unsigned(memory_address(5 downto 2)))
                );

        else

            read_data <= (others => '0');

        end if;

    end process;

    -- ============================================================
    -- SYNCHRONOUS WRITE
    -- ============================================================
    process(clock)
    begin

        if rising_edge(clock) then

            if MemWrite = '1' then

                -- MIPS word-aligned addressing
                DataMem(
                    to_integer(unsigned(memory_address(5 downto 2)))
                ) <= write_data;

            end if;

        end if;

    end process;

end struct;