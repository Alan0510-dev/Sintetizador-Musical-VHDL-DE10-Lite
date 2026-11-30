library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity interfaz_visual is
    port (
        note_id       : in  std_logic_vector(4 downto 0);
        note_gate     : in  std_logic;
        frecuencia_bcd : in std_logic_vector(15 downto 0);
        mostrar_frecuencia : in std_logic;
        nota_valida : in std_logic;
        mode_in       : in  std_logic_vector(1 downto 0);
        waveform_in   : in  std_logic;
        volume_in     : in  std_logic_vector(2 downto 0);
        tempo_in      : in  std_logic_vector(1 downto 0);
        config_field  : in  std_logic_vector(1 downto 0);
        recording     : in  std_logic;
        playing       : in  std_logic;
        metro_on      : in  std_logic;
        i2c_error     : in  std_logic;
        scan_toggle   : in  std_logic;
        pcf_busy      : in  std_logic;
        LEDR          : out std_logic_vector(9 downto 0);
        HEX0          : out std_logic_vector(6 downto 0);
        HEX1          : out std_logic_vector(6 downto 0);
        HEX2          : out std_logic_vector(6 downto 0);
        HEX3          : out std_logic_vector(6 downto 0);
        HEX4          : out std_logic_vector(6 downto 0);
        HEX5          : out std_logic_vector(6 downto 0)
    );
end entity;

architecture rtl of interfaz_visual is
    function seg7(d : std_logic_vector(3 downto 0)) return std_logic_vector is
    begin
        -- Salidas activas en bajo; orden HEX[6:0] = g,f,e,d,c,b,a.
        case d is
            when "0000" => return "1000000";
            when "0001" => return "1111001";
            when "0010" => return "0100100";
            when "0011" => return "0110000";
            when "0100" => return "0011001";
            when "0101" => return "0010010";
            when "0110" => return "0000010";
            when "0111" => return "1111000";
            when "1000" => return "0000000";
            when "1001" => return "0010000";
            when "1010" => return "0001000";
            when "1011" => return "0000011";
            when "1100" => return "1000110";
            when "1101" => return "0100001";
            when "1110" => return "0000110";
            when others => return "0001110";
        end case;
    end function;
    signal led_reg : std_logic_vector(9 downto 0);
begin
    LEDR <= led_reg;
    -- Vista de frecuencia: HEX3..HEX0 muestran cuatro cifras decimales.
    -- HEX5: modo, HEX4: volumen. Vista normal: se preserva la interfaz original.
    HEX0 <= seg7(frecuencia_bcd(3 downto 0)) when mostrar_frecuencia = '1' and nota_valida = '1' else
            seg7("0000") when mostrar_frecuencia = '1' else seg7(note_id(3 downto 0));
    HEX1 <= seg7(frecuencia_bcd(7 downto 4)) when mostrar_frecuencia = '1' and nota_valida = '1' else
            seg7("0000") when mostrar_frecuencia = '1' else seg7("000" & note_id(4));
    HEX2 <= seg7(frecuencia_bcd(11 downto 8)) when mostrar_frecuencia = '1' and nota_valida = '1' else
            seg7("0000") when mostrar_frecuencia = '1' else seg7("00" & mode_in);
    HEX3 <= seg7(frecuencia_bcd(15 downto 12)) when mostrar_frecuencia = '1' and nota_valida = '1' else
            seg7("0000") when mostrar_frecuencia = '1' else seg7("000" & waveform_in);
    HEX4 <= seg7("0" & volume_in);
    HEX5 <= seg7("00" & mode_in) when mostrar_frecuencia = '1' else
            seg7("00" & config_field) when mode_in = "11" else seg7("00" & tempo_in);

    process(note_gate, mode_in, waveform_in, recording, playing, metro_on,
            i2c_error, scan_toggle, pcf_busy)
        variable leds_v : std_logic_vector(9 downto 0);
    begin
        leds_v := (others => '0');
        leds_v(0) := note_gate;
        leds_v(1) := i2c_error;
        leds_v(2) := recording;
        leds_v(3) := playing;
        leds_v(4) := metro_on;
        leds_v(5) := waveform_in;
        leds_v(7 downto 6) := mode_in;
        leds_v(8) := scan_toggle;
        leds_v(9) := pcf_busy;
        led_reg <= leds_v;
    end process;
end architecture;
