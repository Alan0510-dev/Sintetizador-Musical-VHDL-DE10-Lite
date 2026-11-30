library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_sintetizador is
    port (
        CLOCK_50 : in  std_logic;
        KEY      : in  std_logic_vector(1 downto 0);
        SW       : in  std_logic_vector(9 downto 0);
        LEDR     : out std_logic_vector(9 downto 0);
        HEX0     : out std_logic_vector(6 downto 0);
        HEX1     : out std_logic_vector(6 downto 0);
        HEX2     : out std_logic_vector(6 downto 0);
        HEX3     : out std_logic_vector(6 downto 0);
        HEX4     : out std_logic_vector(6 downto 0);
        HEX5     : out std_logic_vector(6 downto 0);
        I2C_SCL  : out std_logic;
        I2C_SDA  : inout std_logic;
        AUDIO_PWM: out std_logic
    );
end entity;

architecture rtl of top_sintetizador is
    signal reset_n : std_logic;

    signal sample_tick : std_logic;
    signal tick_1ms : std_logic;
    signal key1_pulse : std_logic;

    signal pcf_req : std_logic;
    signal pcf_rw : std_logic;
    signal pcf_data_in : std_logic_vector(15 downto 0);
    signal pcf_data_out : std_logic_vector(15 downto 0);
    signal pcf_busy : std_logic;
    signal pcf_done : std_logic;
    signal pcf_ack_error : std_logic;
    signal sda_in : std_logic;
    signal sda_drive_low : std_logic;

    signal keys_raw : std_logic_vector(23 downto 0);
    signal keys_stable : std_logic_vector(23 downto 0);
    signal scan_valid : std_logic;
    signal error_i2c : std_logic;
    signal error_latched : std_logic := '0';
    signal scan_toggle : std_logic := '0';

    signal live_note : std_logic_vector(4 downto 0);
    signal live_gate : std_logic;
    signal live_retrigger : std_logic;

    signal mode_out : std_logic_vector(1 downto 0);
    signal record_active : std_logic;
    signal play_active : std_logic;
    signal metronome_enable : std_logic;
    signal attack_sel : std_logic_vector(1 downto 0);
    signal decay_sel : std_logic_vector(1 downto 0);
    signal sustain_sel : std_logic_vector(1 downto 0);
    signal release_sel : std_logic_vector(1 downto 0);
    signal config_field : std_logic_vector(1 downto 0);
    signal tempo_sel : std_logic_vector(1 downto 0);
    signal waveform_sel : std_logic;
    signal volume_sel : std_logic_vector(2 downto 0);

    signal mem_clear : std_logic;
    signal mem_wr_en : std_logic;
    signal mem_wr_data : std_logic_vector(20 downto 0);
    signal mem_rd_addr : unsigned(5 downto 0);
    signal mem_rd_data : std_logic_vector(20 downto 0);
    signal mem_count : unsigned(6 downto 0);
    signal mem_full : std_logic;
    signal play_gate : std_logic;
    signal play_note : std_logic_vector(4 downto 0);
    signal play_done : std_logic;

    signal audio_gate : std_logic;
    signal audio_note : std_logic_vector(4 downto 0);
    signal audio_retrigger : std_logic;
    signal gate_prev : std_logic := '0';
    signal note_prev : std_logic_vector(4 downto 0) := (others => '0');

    signal phase_out : std_logic_vector(31 downto 0);
    signal wave_sample : signed(15 downto 0);
    signal envelope : unsigned(15 downto 0);
    signal note_sample : signed(15 downto 0);
    signal metro_sample : signed(15 downto 0);
    signal mixed_sample : signed(15 downto 0);
    signal metro_active : std_logic;
    -- Almacena la ultima nota efectivamente tocada, incluso al soltar la tecla.
    signal ultima_nota_display : std_logic_vector(4 downto 0) := (others => '0');
    signal hay_nota_display    : std_logic := '0';
    signal frecuencia_bcd      : std_logic_vector(15 downto 0);
    signal ver_frecuencia      : std_logic;
begin
    reset_n <= KEY(0);

    -- SDA es open-drain: la FPGA solo fuerza cero o libera la linea.
    I2C_SDA <= '0' when sda_drive_low = '1' else 'Z';
    sda_in <= I2C_SDA;

    TICKS : entity work.tick_generator
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            sample_tick => sample_tick, tick_1ms => tick_1ms
        );

    KEY_BUTTON : entity work.button_pulse
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            tick_1ms => tick_1ms, button_n => KEY(1), pulse => key1_pulse
        );

    PCF_DRIVER : entity work.pcf8575_driver
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            req => pcf_req, read_not_write => pcf_rw,
            data_in => pcf_data_in, data_out => pcf_data_out,
            busy => pcf_busy, done => pcf_done, ack_error => pcf_ack_error,
            scl => I2C_SCL, sda_in => sda_in, sda_drive_low => sda_drive_low
        );

    KEYBOARD_SCAN : entity work.teclado_scan
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            pcf_req => pcf_req, pcf_read_not_write => pcf_rw,
            pcf_data_in => pcf_data_in, pcf_data_out => pcf_data_out,
            pcf_busy => pcf_busy, pcf_done => pcf_done,
            pcf_ack_error => pcf_ack_error,
            keys_raw => keys_raw, scan_valid => scan_valid,
            error_i2c => error_i2c
        );

    KEY_DEBOUNCE : entity work.antirrebote
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            scan_valid => scan_valid, keys_raw => keys_raw,
            keys_stable => keys_stable
        );

    KEY_DECODER : entity work.decodificador_notas
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            keys_stable => keys_stable,
            nota_id => live_note, gate => live_gate,
            retrigger => live_retrigger
        );

    CONTROL : entity work.control_principal
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            mode_switch => SW(9 downto 8),
            key1_pulse => key1_pulse,
            adsr_value_sw => SW(3 downto 2),
            tempo_sw => SW(1 downto 0),
            wave_sw => SW(7),
            volume_sw => SW(6 downto 4),
            play_done => play_done,
            mode_out => mode_out,
            record_active => record_active,
            play_active => play_active,
            metronome_enable => metronome_enable,
            attack_sel => attack_sel,
            decay_sel => decay_sel,
            sustain_sel => sustain_sel,
            release_sel => release_sel,
            config_field => config_field,
            tempo_sel => tempo_sel,
            waveform_sel => waveform_sel,
            volume_sel => volume_sel
        );

    MEMORY : entity work.memoria_eventos
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            clear => mem_clear, wr_en => mem_wr_en,
            wr_data => mem_wr_data, rd_addr => mem_rd_addr,
            rd_data => mem_rd_data, event_count => mem_count,
            full => mem_full
        );

    SEQUENCER : entity work.secuenciador
        port map (
            clk => CLOCK_50, reset_n => reset_n, tick_1ms => tick_1ms,
            record_active => record_active, play_active => play_active,
            live_gate => live_gate, live_note => live_note,
            mem_count => mem_count, mem_rd_data => mem_rd_data,
            mem_rd_addr => mem_rd_addr, mem_clear => mem_clear,
            mem_wr_en => mem_wr_en, mem_wr_data => mem_wr_data,
            mem_full => mem_full,
            play_gate => play_gate, play_note => play_note,
            play_done => play_done
        );

    process(mode_out, live_gate, live_note, record_active, play_gate, play_note)
    begin
        audio_gate <= '0';
        audio_note <= live_note;
        case mode_out is
            when "00" =>
                audio_gate <= live_gate;
            when "01" =>
                if record_active = '1' then
                    audio_gate <= live_gate;
                end if;
            when "10" =>
                audio_gate <= play_gate;
                audio_note <= play_note;
            when others =>
                audio_gate <= '0';
        end case;
    end process;

    process(CLOCK_50, reset_n)
    begin
        if reset_n = '0' then
            gate_prev <= '0';
            note_prev <= (others => '0');
            audio_retrigger <= '0';
        elsif rising_edge(CLOCK_50) then
            audio_retrigger <= '0';
            if audio_gate = '1' and (gate_prev = '0' or audio_note /= note_prev) then
                audio_retrigger <= '1';
            end if;
            gate_prev <= audio_gate;
            note_prev <= audio_note;
        end if;
    end process;

    DDS : entity work.dds_core
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            sample_tick => sample_tick, retrigger => audio_retrigger,
            note_id => audio_note, phase_out => phase_out
        );

    WAVEFORM : entity work.generador_ondas
        port map (
            phase_in => phase_out, waveform_sel => waveform_sel,
            sample_out => wave_sample
        );

    ADSR_INST : entity work.adsr
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            sample_tick => sample_tick, gate => audio_gate,
            retrigger => audio_retrigger,
            attack_sel => attack_sel, decay_sel => decay_sel,
            sustain_sel => sustain_sel, release_sel => release_sel,
            envelope => envelope
        );

    DIGITAL_VOLUME : entity work.volumen_digital
        port map (
            sample_in => wave_sample, envelope => envelope,
            volume_sel => volume_sel, sample_out => note_sample
        );

    metro_active <= metronome_enable when (mode_out = "00" or (mode_out = "01" and record_active = '1')) else '0';

    METRONOME : entity work.metronomo
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            sample_tick => sample_tick, enable => metro_active,
            tempo_sel => tempo_sel, sample_out => metro_sample
        );

    MIXER : entity work.mezclador_audio
        port map (
            note_sample => note_sample,
            metro_sample => metro_sample,
            audio_sample => mixed_sample
        );

    PWM_OUTPUT : entity work.pwm_audio
        port map (
            clk => CLOCK_50, reset_n => reset_n,
            audio_sample => mixed_sample, pwm_out => AUDIO_PWM
        );

    process(CLOCK_50, reset_n)
    begin
        if reset_n = '0' then
            error_latched <= '0';
            scan_toggle <= '0';
        elsif rising_edge(CLOCK_50) then
            if error_i2c = '1' then
                error_latched <= '1';
            end if;
            if scan_valid = '1' then
                scan_toggle <= not scan_toggle;
            end if;
        end if;
    end process;

    -- SW3 alterna entre visualizacion original y frecuencia excepto en
    -- configuracion (11), donde SW[3:2] siguen configurando ADSR.
    ver_frecuencia <= SW(3) when mode_out /= "11" else '0';

    process(CLOCK_50, reset_n)
    begin
        if reset_n = '0' then
            ultima_nota_display <= (others => '0');
            hay_nota_display <= '0';
        elsif rising_edge(CLOCK_50) then
            if audio_gate = '1' then
                ultima_nota_display <= audio_note;
                hay_nota_display <= '1';
            end if;
        end if;
    end process;

    FREQ_DISPLAY : entity work.frecuencia_display
        port map (
            note_id => ultima_nota_display,
            frecuencia_bcd => frecuencia_bcd
        );

    DISPLAY : entity work.interfaz_visual
        port map (
            note_id => ultima_nota_display,
            note_gate => audio_gate,
            frecuencia_bcd => frecuencia_bcd,
            mostrar_frecuencia => ver_frecuencia,
            nota_valida => hay_nota_display,
            mode_in => mode_out,
            waveform_in => waveform_sel,
            volume_in => volume_sel,
            tempo_in => tempo_sel,
            config_field => config_field,
            recording => record_active,
            playing => play_active,
            metro_on => metro_active,
            i2c_error => error_latched,
            scan_toggle => scan_toggle,
            pcf_busy => pcf_busy,
            LEDR => LEDR,
            HEX0 => HEX0, HEX1 => HEX1, HEX2 => HEX2,
            HEX3 => HEX3, HEX4 => HEX4, HEX5 => HEX5
        );
end architecture;