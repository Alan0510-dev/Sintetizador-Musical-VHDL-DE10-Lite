library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity decodificador_notas is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        keys_stable  : in  std_logic_vector(23 downto 0);
        nota_id      : out std_logic_vector(4 downto 0);
        gate         : out std_logic;
        retrigger    : out std_logic
    );
end entity;

architecture rtl of decodificador_notas is
    signal note_reg      : std_logic_vector(4 downto 0) := (others => '0');
    signal gate_reg      : std_logic := '0';
    signal retrigger_reg : std_logic := '0';
begin
    nota_id   <= note_reg;
    gate      <= gate_reg;
    retrigger <= retrigger_reg;

    process(clk, reset_n)
        variable found_v    : boolean;
        variable selected_v : integer range 0 to 23;
    begin
        if reset_n = '0' then
            note_reg <= (others => '0');
            gate_reg <= '0';
            retrigger_reg <= '0';
        elsif rising_edge(clk) then
            found_v := false;
            selected_v := 0;
            retrigger_reg <= '0';

            -- Prioridad fija: si hay varias teclas, se selecciona la mas aguda.
            for i in 0 to 23 loop
                if keys_stable(i) = '1' then
                    found_v := true;
                    selected_v := i;
                end if;
            end loop;

            if found_v then
                if gate_reg = '0' or note_reg /= std_logic_vector(to_unsigned(selected_v, 5)) then
                    retrigger_reg <= '1';
                end if;
                note_reg <= std_logic_vector(to_unsigned(selected_v, 5));
                gate_reg <= '1';
            else
                gate_reg <= '0';
                -- Se conserva note_reg para que ADSR pueda terminar RELEASE
                -- sobre la ultima frecuencia tocada.
            end if;
        end if;
    end process;
end architecture;
