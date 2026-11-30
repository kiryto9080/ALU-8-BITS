-- =========================================================================
-- ALU COMBINACIONAL DE 8 BITS
-- Operaciones: ADD, SUB, INC, DEC, AND, OR, XOR, NOT, SHL, SHR, EQ, GT
-- Banderas:    Z (cero), N (negativo), C (acarreo), V (desbordamiento)
-- =========================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu8 is
    port (
        A  : in  std_logic_vector(7 downto 0);
        B  : in  std_logic_vector(7 downto 0);
        OP : in  std_logic_vector(3 downto 0);
        Y  : out std_logic_vector(7 downto 0);
        Z  : out std_logic;
        N  : out std_logic;
        C  : out std_logic;
        V  : out std_logic
    );
end entity alu8;

architecture rtl of alu8 is

    signal sub_ctrl  : std_logic;
    signal b_mux     : std_logic_vector(7 downto 0);
    signal b_inv_mux : std_logic_vector(7 downto 0);
    signal carry_bus : std_logic_vector(8 downto 0);
    signal axb_bus   : std_logic_vector(7 downto 0);
    signal y_arith   : std_logic_vector(7 downto 0);
    signal c_arith   : std_logic;
    signal v_arith   : std_logic;

    signal y_logic   : std_logic_vector(7 downto 0);
    signal y_shift   : std_logic_vector(7 downto 0);
    signal y_comp    : std_logic_vector(7 downto 0);
    signal y_mux     : std_logic_vector(7 downto 0);

begin

    -- =====================================================================
    -- BLOQUE 1: UNIDAD ARITMETICA COMPARTIDA (ADD, SUB, INC, DEC)
    -- =====================================================================
    sub_ctrl <= '1' when (OP = "0001" or OP = "0011") else '0';

    process(B, OP)
    begin
        case OP is
            when "0000" | "0001" => b_mux <= B;
            when "0010"          => b_mux <= "00000000";
            when "0011"          => b_mux <= "00000001";
            when others          => b_mux <= "00000000";
        end case;
    end process;

    b_inv_mux <= b_mux when sub_ctrl = '0' else (not b_mux);

    carry_bus(0) <= '1' when (OP = "0001" or OP = "0010" or OP = "0011") else '0';

    -- Cadena de 8 sumadores completos (ripple-carry)
    gen_rca : for i in 0 to 7 generate
        axb_bus(i)     <= A(i) xor b_inv_mux(i);
        y_arith(i)     <= axb_bus(i) xor carry_bus(i);
        carry_bus(i+1) <= (A(i) and b_inv_mux(i)) or (carry_bus(i) and axb_bus(i));
    end generate gen_rca;

    c_arith <= carry_bus(8);
    v_arith <= carry_bus(8) xor carry_bus(7);

    -- =====================================================================
    -- BLOQUE 2: UNIDAD LOGICA (AND, OR, XOR, NOT)
    -- =====================================================================
    process(A, B, OP)
    begin
        case OP is
            when "0100" => y_logic <= A and B;
            when "0101" => y_logic <= A or B;
            when "0110" => y_logic <= A xor B;
            when "0111" => y_logic <= not A;
            when others => y_logic <= "00000000";
        end case;
    end process;

    -- =====================================================================
    -- BLOQUE 3: UNIDAD DE DESPLAZAMIENTO (SHL, SHR)
    -- =====================================================================
    process(A, OP)
    begin
        case OP is
            when "1000" => y_shift <= A(6 downto 0) & '0';
            when "1001" => y_shift <= '0' & A(7 downto 1);
            when others => y_shift <= "00000000";
        end case;
    end process;

    -- =====================================================================
    -- BLOQUE 4: COMPARADOR SIN SIGNO (EQ, GT)
    -- =====================================================================
    process(A, B, OP)
    begin
        y_comp <= "00000000";
        if OP = "1010" then
            if unsigned(A) = unsigned(B) then
                y_comp <= "00000001";
            end if;
        elsif OP = "1011" then
            if unsigned(A) > unsigned(B) then
                y_comp <= "00000001";
            end if;
        end if;
    end process;

    -- =====================================================================
    -- BLOQUE 5: MULTIPLEXOR DE SALIDA Y BANDERAS (Z, N, C, V)
    -- =====================================================================
    process(OP, y_arith, y_logic, y_shift, y_comp)
    begin
        case OP is
            when "0000" | "0001" | "0010" | "0011" => y_mux <= y_arith;
            when "0100" | "0101" | "0110" | "0111" => y_mux <= y_logic;
            when "1000" | "1001"                   => y_mux <= y_shift;
            when "1010" | "1011"                   => y_mux <= y_comp;
            when others                            => y_mux <= "00000000";
        end case;
    end process;

    Y <= y_mux;
    Z <= '1' when y_mux = "00000000" else '0';
    N <= '0' when (OP(3 downto 2) = "11") else y_mux(7);
    C <= c_arith when (OP(3 downto 2) = "00") else '0';
    V <= v_arith when (OP(3 downto 2) = "00") else '0';

end architecture rtl;
