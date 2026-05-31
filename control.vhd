-- ============================================================
-- control.vhd
-- Control Unit for Single-Cycle MIPS 32-bit Processor
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control is
    port (
        opcode      : in  std_logic_vector(5 downto 0);

        RegDst      : out std_logic;
        ALUSrc      : out std_logic;
        MemToReg    : out std_logic;
        RegWrite    : out std_logic;
        MemRead     : out std_logic;
        MemWrite    : out std_logic;
        Branch      : out std_logic;
        Jump        : out std_logic;

        ALUOp       : out std_logic_vector(1 downto 0)
    );
end control;

architecture struct of control is
begin

    process(opcode)
    begin
        RegDst   <= '0';
        ALUSrc   <= '0';
        MemToReg <= '0';
        RegWrite <= '0';
        MemRead  <= '0';
        MemWrite <= '0';
        Branch   <= '0';
        Jump     <= '0';
        ALUOp    <= "00";

        case opcode is

            -- R-type
            when "000000" =>
                RegDst   <= '1';
                ALUSrc   <= '0';
                MemToReg <= '0';
                RegWrite <= '1';
                MemRead  <= '0';
                MemWrite <= '0';
                Branch   <= '0';
                Jump     <= '0';
                ALUOp    <= "10";

            -- addi: ALUOp changed to "10" (same as R-type, force add via funct)
            -- NOTE: For addi we use ALUOp "10" but funct field is not used;
            -- execute will handle add when ALUSrc='1' and ALUOp="10"
            -- UPDATED: per request, addi now uses ALUOp "10"
            when "001000" =>
                RegDst   <= '0';
                ALUSrc   <= '1';
                MemToReg <= '0';
                RegWrite <= '1';
                MemRead  <= '0';
                MemWrite <= '0';
                Branch   <= '0';
                Jump     <= '0';
                ALUOp    <= "10";

            -- lw
            when "100011" =>
                RegDst   <= '0';
                ALUSrc   <= '1';
                MemToReg <= '1';
                RegWrite <= '1';
                MemRead  <= '1';
                MemWrite <= '0';
                Branch   <= '0';
                Jump     <= '0';
                ALUOp    <= "00";

            -- sw
            when "101011" =>
                RegDst   <= '0';
                ALUSrc   <= '1';
                MemToReg <= '0';
                RegWrite <= '0';
                MemRead  <= '0';
                MemWrite <= '1';
                Branch   <= '0';
                Jump     <= '0';
                ALUOp    <= "00";

            -- beq
            when "000100" =>
                RegDst   <= '0';
                ALUSrc   <= '0';
                MemToReg <= '0';
                RegWrite <= '0';
                MemRead  <= '0';
                MemWrite <= '0';
                Branch   <= '1';
                Jump     <= '0';
                ALUOp    <= "01";

            -- j
            when "000010" =>
                RegDst   <= '0';
                ALUSrc   <= '0';
                MemToReg <= '0';
                RegWrite <= '0';
                MemRead  <= '0';
                MemWrite <= '0';
                Branch   <= '0';
                Jump     <= '1';
                ALUOp    <= "00";

            when others =>
                RegDst   <= '0';
                ALUSrc   <= '0';
                MemToReg <= '0';
                RegWrite <= '0';
                MemRead  <= '0';
                MemWrite <= '0';
                Branch   <= '0';
                Jump     <= '0';
                ALUOp    <= "00";

        end case;
    end process;

end struct;