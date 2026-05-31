-- ============================================================
-- execute.vhd
-- Execute (ALU) Module for Single-Cycle MIPS 32-bit Processor
--
-- UPDATED:
--   - addi now correctly uses ALUOp = "10"
--   - branch_addr uses PC_out + (immediate << 2)
--   - sll and srl added
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity execute is
    port (
        register_rs     : in  std_logic_vector(31 downto 0);
        register_rt     : in  std_logic_vector(31 downto 0);
        immediate       : in  std_logic_vector(31 downto 0);

        ALUOp           : in  std_logic_vector(1 downto 0);
        ALUSrc          : in  std_logic;
        Branch          : in  std_logic;

        funct           : in  std_logic_vector(5 downto 0);

        PC_out          : in  std_logic_vector(31 downto 0);

        alu_result      : out std_logic_vector(31 downto 0);
        branch_addr     : out std_logic_vector(31 downto 0);
        branch_decision : out std_logic
    );
end execute;

architecture struct of execute is

    signal alu_input_b  : std_logic_vector(31 downto 0);
    signal alu_output   : std_logic_vector(31 downto 0);
    signal zero         : std_logic;

begin

    -- =========================================================
    -- ALU Source MUX
    -- =========================================================
    alu_input_b <= immediate when ALUSrc = '1'
                   else register_rt;

    -- =========================================================
    -- Branch Address Calculation
    -- branch_target = PC+4 + (sign_extended_immediate << 2)
    -- =========================================================
    branch_addr <= std_logic_vector(
                       signed(PC_out) +
                       shift_left(signed(immediate), 2)
                   );

    -- =========================================================
    -- Branch Decision
    -- =========================================================
    branch_decision <= Branch and zero;

    -- =========================================================
    -- ALU
    -- =========================================================
    process(register_rs, register_rt, alu_input_b,
            ALUOp, funct, immediate)
        
        variable result : std_logic_vector(31 downto 0);
        variable shamt  : integer;

    begin

        result := (others => '0');

        -- =====================================================
        -- ALUOp Decode
        -- =====================================================
        case ALUOp is

            -- =================================================
            -- ALUOp = "10"
            -- R-type instructions OR addi
            -- =================================================
            when "10" =>

                -- ---------------------------------------------
                -- addi
                -- ALUSrc='1' means immediate arithmetic
                -- ---------------------------------------------
                if ALUSrc = '1' then

                    result := std_logic_vector(
                                  signed(register_rs) +
                                  signed(alu_input_b)
                              );

                -- ---------------------------------------------
                -- R-type instruction decode
                -- ---------------------------------------------
                else

                    case funct is

                        -- add
                        when "100000" =>
                            result := std_logic_vector(
                                          signed(register_rs) +
                                          signed(alu_input_b)
                                      );

                        -- sub
                        when "100010" =>
                            result := std_logic_vector(
                                          signed(register_rs) -
                                          signed(alu_input_b)
                                      );

                        -- and
                        when "100100" =>
                            result := register_rs and alu_input_b;

                        -- or
                        when "100101" =>
                            result := register_rs or alu_input_b;

                        -- slt
                        when "101010" =>
                            if signed(register_rs) <
                               signed(alu_input_b) then
                                result := X"00000001";
                            else
                                result := X"00000000";
                            end if;

                        -- sll
                        when "000000" =>
                            shamt := to_integer(
                                         unsigned(immediate(10 downto 6))
                                     );

                            result := std_logic_vector(
                                          shift_left(
                                              unsigned(register_rt),
                                              shamt
                                          )
                                      );

                        -- srl
                        when "000010" =>
                            shamt := to_integer(
                                         unsigned(immediate(10 downto 6))
                                     );

                            result := std_logic_vector(
                                          shift_right(
                                              unsigned(register_rt),
                                              shamt
                                          )
                                      );

                        when others =>
                            result := (others => '0');

                    end case;

                end if;

            -- =================================================
            -- BEQ
            -- subtract registers for comparison
            -- =================================================
            when "01" =>

                result := std_logic_vector(
                              signed(register_rs) -
                              signed(alu_input_b)
                          );

            -- =================================================
            -- LW / SW
            -- base + offset
            -- =================================================
            when "00" =>

                result := std_logic_vector(
                              signed(register_rs) +
                              signed(alu_input_b)
                          );

            when others =>
                result := (others => '0');

        end case;

        -- =====================================================
        -- Output
        -- =====================================================
        alu_output <= result;

        -- =====================================================
        -- Zero Flag
        -- =====================================================
        if result = X"00000000" then
            zero <= '1';
        else
            zero <= '0';
        end if;

    end process;

    -- =========================================================
    -- Final ALU Result
    -- =========================================================
    alu_result <= alu_output;

end struct;