-- ============================================================
-- MIPS.vhd
-- Top-Level Wrapper for Single-Cycle MIPS 32-bit Processor
--
-- UPDATED:
--   - Register address signals changed from 3-bit to 5-bit
--     to match 32-register decode and writeback
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MIPS is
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
end MIPS;

architecture struct of MIPS is

    -- ============================================================
    -- COMPONENT DECLARATIONS
    -- ============================================================

    component fetch is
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
    end component;

    component control is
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
    end component;

    component decode is
        port (
            instruction     : in  std_logic_vector(31 downto 0);
            register_data1  : in  std_logic_vector(31 downto 0);
            register_data2  : in  std_logic_vector(31 downto 0);
            -- UPDATED: 5-bit
            rs_addr         : out std_logic_vector(4 downto 0);
            rt_addr         : out std_logic_vector(4 downto 0);
            rd_addr         : out std_logic_vector(4 downto 0);
            register_rs     : out std_logic_vector(31 downto 0);
            register_rt     : out std_logic_vector(31 downto 0);
            immediate       : out std_logic_vector(31 downto 0);
            jump_addr       : out std_logic_vector(31 downto 0)
        );
    end component;

    component execute is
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
    end component;

    component memory is
        port (
            clock          : in  std_logic;
            MemRead        : in  std_logic;
            MemWrite       : in  std_logic;
            memory_address : in  std_logic_vector(31 downto 0);
            write_data     : in  std_logic_vector(31 downto 0);
            read_data      : out std_logic_vector(31 downto 0)
        );
    end component;

    component writeback is
        port (
            clock           : in  std_logic;
            reset           : in  std_logic;
            RegWrite        : in  std_logic;
            RegDst          : in  std_logic;
            MemToReg        : in  std_logic;
            -- UPDATED: 5-bit
            rt_addr         : in  std_logic_vector(4 downto 0);
            rd_addr         : in  std_logic_vector(4 downto 0);
            alu_result      : in  std_logic_vector(31 downto 0);
            read_data       : in  std_logic_vector(31 downto 0);
            register_data1  : out std_logic_vector(31 downto 0);
            register_data2  : out std_logic_vector(31 downto 0);
            rs_addr         : in  std_logic_vector(4 downto 0);
            read_rt_addr    : in  std_logic_vector(4 downto 0)
        );
    end component;

    -- ============================================================
    -- INTERNAL SIGNALS
    -- ============================================================

    signal PC_out            : std_logic_vector(31 downto 0);
    signal instruction       : std_logic_vector(31 downto 0);

    signal RegDst            : std_logic;
    signal ALUSrc            : std_logic;
    signal MemToReg          : std_logic;
    signal RegWrite          : std_logic;
    signal MemRead           : std_logic;
    signal MemWrite          : std_logic;
    signal Branch            : std_logic;
    signal Jump              : std_logic;
    signal ALUOp             : std_logic_vector(1 downto 0);

    -- UPDATED: 5-bit register addresses
    signal rs_addr           : std_logic_vector(4 downto 0);
    signal rt_addr           : std_logic_vector(4 downto 0);
    signal rd_addr           : std_logic_vector(4 downto 0);

    signal register_rs       : std_logic_vector(31 downto 0);
    signal register_rt       : std_logic_vector(31 downto 0);
    signal register_data1    : std_logic_vector(31 downto 0);
    signal register_data2    : std_logic_vector(31 downto 0);
    signal immediate         : std_logic_vector(31 downto 0);
    signal jump_addr         : std_logic_vector(31 downto 0);

    signal alu_result        : std_logic_vector(31 downto 0);
    signal branch_addr       : std_logic_vector(31 downto 0);
    signal branch_decision   : std_logic;

    signal read_data         : std_logic_vector(31 downto 0);
    signal funct             : std_logic_vector(5 downto 0);

begin

    funct <= instruction(5 downto 0);

    -- ============================================================
    -- FETCH STAGE
    -- ============================================================
    fetch_unit : fetch
        port map (
            clock           => clock,
            reset           => reset,
            branch_decision => branch_decision,
            jump_decision   => Jump,
            branch_addr     => branch_addr,
            jump_addr       => jump_addr,
            PC_out          => PC_out,
            instruction     => instruction
        );

    -- ============================================================
    -- CONTROL STAGE
    -- ============================================================
    control_unit : control
        port map (
            opcode      => instruction(31 downto 26),
            RegDst      => RegDst,
            ALUSrc      => ALUSrc,
            MemToReg    => MemToReg,
            RegWrite    => RegWrite,
            MemRead     => MemRead,
            MemWrite    => MemWrite,
            Branch      => Branch,
            Jump        => Jump,
            ALUOp       => ALUOp
        );

    -- ============================================================
    -- DECODE STAGE
    -- ============================================================
    decode_unit : decode
        port map (
            instruction     => instruction,
            register_data1  => register_data1,
            register_data2  => register_data2,
            rs_addr         => rs_addr,
            rt_addr         => rt_addr,
            rd_addr         => rd_addr,
            register_rs     => register_rs,
            register_rt     => register_rt,
            immediate       => immediate,
            jump_addr       => jump_addr
        );

    -- ============================================================
    -- EXECUTE STAGE
    -- ============================================================
    execute_unit : execute
        port map (
            register_rs     => register_rs,
            register_rt     => register_rt,
            immediate       => immediate,
            ALUOp           => ALUOp,
            ALUSrc          => ALUSrc,
            Branch          => Branch,
            funct           => funct,
            PC_out          => PC_out,
            alu_result      => alu_result,
            branch_addr     => branch_addr,
            branch_decision => branch_decision
        );

    -- ============================================================
    -- MEMORY STAGE
    -- ============================================================
    memory_unit : memory
        port map (
            clock          => clock,
            MemRead        => MemRead,
            MemWrite       => MemWrite,
            memory_address => alu_result,
            write_data     => register_rt,
            read_data      => read_data
        );

    -- ============================================================
    -- WRITEBACK STAGE
    -- ============================================================
    writeback_unit : writeback
        port map (
            clock           => clock,
            reset           => reset,
            RegWrite        => RegWrite,
            RegDst          => RegDst,
            MemToReg        => MemToReg,
            rt_addr         => rt_addr,
            rd_addr         => rd_addr,
            alu_result      => alu_result,
            read_data       => read_data,
            register_data1  => register_data1,
            register_data2  => register_data2,
            rs_addr         => rs_addr,
            read_rt_addr    => rt_addr
        );

    -- ============================================================
    -- TESTBENCH OUTPUTS
    -- ============================================================
    PC_out_tb      <= PC_out;
    instruction_tb <= instruction;
    register_rs_tb <= register_rs;
    register_rt_tb <= register_rt;
    immediate_tb   <= immediate;
    alu_result_tb  <= alu_result;
    read_data_tb   <= read_data;
    branch_addr_tb <= branch_addr;
    branch_dec_tb  <= branch_decision;
    jump_dec_tb    <= Jump;
    RegWrite_tb    <= RegWrite;
    MemRead_tb     <= MemRead;
    MemWrite_tb    <= MemWrite;
    ALUOp_tb       <= ALUOp;

end struct;