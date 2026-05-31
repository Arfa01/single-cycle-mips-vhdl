-- ============================================================
-- writeback.vhd
-- Writeback Stage for Single-Cycle MIPS Processor
-- UPDATED: 32 registers, 5-bit addresses
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity writeback is
    port (
        clock           : in  std_logic;
        reset           : in  std_logic;

        RegWrite        : in  std_logic;
        RegDst          : in  std_logic;
        MemToReg        : in  std_logic;

        rt_addr         : in  std_logic_vector(4 downto 0);
        rd_addr         : in  std_logic_vector(4 downto 0);

        alu_result      : in  std_logic_vector(31 downto 0);
        read_data       : in  std_logic_vector(31 downto 0);

        register_data1  : out std_logic_vector(31 downto 0);
        register_data2  : out std_logic_vector(31 downto 0);

        rs_addr         : in  std_logic_vector(4 downto 0);
        read_rt_addr    : in  std_logic_vector(4 downto 0)
    );
end writeback;

architecture struct of writeback is

    type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);

    signal RegFile : reg_array := (
        X"00000000", X"00000001", X"00000002", X"00000003",
        X"00000004", X"00000005", X"00000006", X"00000007",
        X"00000008", X"00000009", X"0000000A", X"0000000B",
        X"0000000C", X"0000000D", X"0000000E", X"0000000F",
        X"00000010", X"00000011", X"00000012", X"00000013",
        X"00000014", X"00000015", X"00000016", X"00000017",
        X"00000018", X"00000019", X"0000001A", X"0000001B",
        X"0000001C", X"0000001D", X"0000001E", X"0000001F"
    );

    signal write_register : std_logic_vector(4 downto 0);
    signal write_data     : std_logic_vector(31 downto 0);

begin

    write_register <= rd_addr when RegDst = '1' else rt_addr;

    write_data <= read_data when MemToReg = '1' else alu_result;

    register_data1 <= RegFile(to_integer(unsigned(rs_addr)));
    register_data2 <= RegFile(to_integer(unsigned(read_rt_addr)));

    process(clock, reset)
    begin
        if reset = '1' then
            RegFile(0)  <= X"00000000"; RegFile(1)  <= X"00000001";
            RegFile(2)  <= X"00000002"; RegFile(3)  <= X"00000003";
            RegFile(4)  <= X"00000004"; RegFile(5)  <= X"00000005";
            RegFile(6)  <= X"00000006"; RegFile(7)  <= X"00000007";
            RegFile(8)  <= X"00000008"; RegFile(9)  <= X"00000009";
            RegFile(10) <= X"0000000A"; RegFile(11) <= X"0000000B";
            RegFile(12) <= X"0000000C"; RegFile(13) <= X"0000000D";
            RegFile(14) <= X"0000000E"; RegFile(15) <= X"0000000F";
            RegFile(16) <= X"00000010"; RegFile(17) <= X"00000011";
            RegFile(18) <= X"00000012"; RegFile(19) <= X"00000013";
            RegFile(20) <= X"00000014"; RegFile(21) <= X"00000015";
            RegFile(22) <= X"00000016"; RegFile(23) <= X"00000017";
            RegFile(24) <= X"00000018"; RegFile(25) <= X"00000019";
            RegFile(26) <= X"0000001A"; RegFile(27) <= X"0000001B";
            RegFile(28) <= X"0000001C"; RegFile(29) <= X"0000001D";
            RegFile(30) <= X"0000001E"; RegFile(31) <= X"0000001F";

        elsif falling_edge(clock) then
            if RegWrite = '1' then
                if write_register /= "00000" then
                    RegFile(to_integer(unsigned(write_register))) <= write_data;
                end if;
            end if;
        end if;
    end process;

end struct;