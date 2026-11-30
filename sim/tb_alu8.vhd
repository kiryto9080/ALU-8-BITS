-- =========================================================================
-- TESTBENCH AUTOVERIFICABLE PARA alu8
-- =========================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_alu8 is
end entity tb_alu8;

architecture sim of tb_alu8 is

    signal A, B, Y     : std_logic_vector(7 downto 0) := (others => '0');
    signal OP          : std_logic_vector(3 downto 0) := (others => '0');
    signal Z, N, C, V  : std_logic;

begin

    dut : entity work.alu8
        port map (A => A, B => B, OP => OP, Y => Y, Z => Z, N => N, C => C, V => V);

    stim : process
        variable errores : integer := 0;

        procedure probar (
            nombre : in string;
            a_in   : in std_logic_vector(7 downto 0);
            b_in   : in std_logic_vector(7 downto 0);
            op_in  : in std_logic_vector(3 downto 0);
            y_exp  : in std_logic_vector(7 downto 0);
            z_exp, n_exp, c_exp, v_exp : in std_logic
        ) is
        begin
            A  <= a_in;
            B  <= b_in;
            OP <= op_in;
            wait for 10 ns;
            if Y /= y_exp or Z /= z_exp or N /= n_exp or C /= c_exp or V /= v_exp then
                report "FALLO " & nombre &
                       ": Y=" & integer'image(to_integer(unsigned(Y))) &
                       " esperado=" & integer'image(to_integer(unsigned(y_exp))) &
                       " ZNCV=" & std_logic'image(Z) & std_logic'image(N) &
                                  std_logic'image(C) & std_logic'image(V)
                    severity error;
                errores := errores + 1;
            end if;
        end procedure;

    begin
        --      nombre          A      B      OP      Y_esp   Z    N    C    V
        -- Aritméticas
        probar("ADD simple",  x"05", x"03", "0000", x"08", '0', '0', '0', '0');
        probar("ADD overflow",x"7F", x"01", "0000", x"80", '0', '1', '0', '1');
        probar("ADD carry",   x"FF", x"01", "0000", x"00", '1', '0', '1', '0');
        probar("SUB simple",  x"05", x"03", "0001", x"02", '0', '0', '1', '0');
        probar("SUB negativo",x"03", x"05", "0001", x"FE", '0', '1', '0', '0');
        probar("SUB overflow",x"80", x"01", "0001", x"7F", '0', '0', '1', '1');
        probar("INC FF",      x"FF", x"00", "0010", x"00", '1', '0', '1', '0');
        probar("DEC 00",      x"00", x"00", "0011", x"FF", '0', '1', '0', '0');
        probar("DEC 80",      x"80", x"00", "0011", x"7F", '0', '0', '1', '1');
        -- Lógicas
        probar("AND",         x"F0", x"3C", "0100", x"30", '0', '0', '0', '0');
        probar("OR",          x"F0", x"0F", "0101", x"FF", '0', '1', '0', '0');
        probar("XOR cero",    x"AA", x"AA", "0110", x"00", '1', '0', '0', '0');
        probar("NOT",         x"0F", x"00", "0111", x"F0", '0', '1', '0', '0');
        -- Desplazamientos
        probar("SHL",         x"81", x"00", "1000", x"02", '0', '0', '0', '0');
        probar("SHR",         x"81", x"00", "1001", x"40", '0', '0', '0', '0');
        -- Comparaciones
        probar("EQ iguales",  x"42", x"42", "1010", x"01", '0', '0', '0', '0');
        probar("EQ distintos",x"42", x"43", "1010", x"00", '1', '0', '0', '0');
        probar("GT verdadero",x"90", x"10", "1011", x"01", '0', '0', '0', '0');
        probar("GT falso",    x"10", x"90", "1011", x"00", '1', '0', '0', '0');
        -- Código no usado
        probar("OP invalido", x"FF", x"FF", "1111", x"00", '1', '0', '0', '0');

        if errores = 0 then
            report "TODAS LAS PRUEBAS PASARON" severity note;
        else
            report integer'image(errores) & " PRUEBA(S) FALLARON" severity failure;
        end if;
        wait;
    end process;

end architecture sim;
