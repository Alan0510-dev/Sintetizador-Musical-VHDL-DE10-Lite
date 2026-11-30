library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Tabla de frecuencias nominales de C4 a B5, redondeadas a Hz.
-- HEX[3:0] presenta cuatro digitos BCD (0000-0999).
-- Es la frecuencia musical objetivo, no un frecuencimetro de la senal analogica.
entity frecuencia_display is
    port (
        note_id        : in  std_logic_vector(4 downto 0);
        frecuencia_bcd : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of frecuencia_display is
begin
    process(note_id)
    begin
        case note_id is
            when "00000" => frecuencia_bcd <= "0000001001100010"; -- 00: 262 Hz
            when "00001" => frecuencia_bcd <= "0000001001110111"; -- 01: 277 Hz
            when "00010" => frecuencia_bcd <= "0000001010010100"; -- 02: 294 Hz
            when "00011" => frecuencia_bcd <= "0000001100010001"; -- 03: 311 Hz
            when "00100" => frecuencia_bcd <= "0000001100110000"; -- 04: 330 Hz
            when "00101" => frecuencia_bcd <= "0000001101001001"; -- 05: 349 Hz
            when "00110" => frecuencia_bcd <= "0000001101110000"; -- 06: 370 Hz
            when "00111" => frecuencia_bcd <= "0000001110010010"; -- 07: 392 Hz
            when "01000" => frecuencia_bcd <= "0000010000010101"; -- 08: 415 Hz
            when "01001" => frecuencia_bcd <= "0000010001000000"; -- 09: 440 Hz
            when "01010" => frecuencia_bcd <= "0000010001100110"; -- 10: 466 Hz
            when "01011" => frecuencia_bcd <= "0000010010010100"; -- 11: 494 Hz
            when "01100" => frecuencia_bcd <= "0000010100100011"; -- 12: 523 Hz
            when "01101" => frecuencia_bcd <= "0000010101010100"; -- 13: 554 Hz
            when "01110" => frecuencia_bcd <= "0000010110000111"; -- 14: 587 Hz
            when "01111" => frecuencia_bcd <= "0000011000100010"; -- 15: 622 Hz
            when "10000" => frecuencia_bcd <= "0000011001011001"; -- 16: 659 Hz
            when "10001" => frecuencia_bcd <= "0000011010011000"; -- 17: 698 Hz
            when "10010" => frecuencia_bcd <= "0000011101000000"; -- 18: 740 Hz
            when "10011" => frecuencia_bcd <= "0000011110000100"; -- 19: 784 Hz
            when "10100" => frecuencia_bcd <= "0000100000110001"; -- 20: 831 Hz
            when "10101" => frecuencia_bcd <= "0000100010000000"; -- 21: 880 Hz
            when "10110" => frecuencia_bcd <= "0000100100110010"; -- 22: 932 Hz
            when "10111" => frecuencia_bcd <= "0000100110001000"; -- 23: 988 Hz
            when others => frecuencia_bcd <= (others => '0');
        end case;
    end process;
end architecture;
