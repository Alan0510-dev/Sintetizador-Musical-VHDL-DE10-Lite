library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity control_principal is
    port (
        clk             : in  std_logic;
        reset_n         : in  std_logic;
        mode_switch     : in  std_logic_vector(1 downto 0);
        key1_pulse      : in  std_logic;
        adsr_value_sw   : in  std_logic_vector(1 downto 0);
        tempo_sw        : in  std_logic_vector(1 downto 0);
        wave_sw         : in  std_logic;
        volume_sw       : in  std_logic_vector(2 downto 0);
        play_done       : in  std_logic;

        mode_out        : out std_logic_vector(1 downto 0);
        record_active   : out std_logic;
        play_active     : out std_logic;
        metronome_enable: out std_logic;
        attack_sel      : out std_logic_vector(1 downto 0);
        decay_sel       : out std_logic_vector(1 downto 0);
        sustain_sel     : out std_logic_vector(1 downto 0);
        release_sel     : out std_logic_vector(1 downto 0);
        config_field    : out std_logic_vector(1 downto 0);
        tempo_sel       : out std_logic_vector(1 downto 0);
        waveform_sel    : out std_logic;
        volume_sel      : out std_logic_vector(2 downto 0)
    );
end entity;

architecture rtl of control_principal is
    signal mode_reg : std_logic_vector(1 downto 0) := "00";
    signal mode_prev : std_logic_vector(1 downto 0) := "00";
    signal record_reg : std_logic := '0';
    signal play_reg : std_logic := '0';
    signal metro_reg : std_logic := '0';
    signal field_reg : unsigned(1 downto 0) := (others => '0');
    signal attack_reg : std_logic_vector(1 downto 0) := "00";
    signal decay_reg : std_logic_vector(1 downto 0) := "00";
    signal sustain_reg : std_logic_vector(1 downto 0) := "01";
    signal release_reg : std_logic_vector(1 downto 0) := "01";
begin
    mode_out <= mode_reg;
    record_active <= record_reg;
    play_active <= play_reg;
    metronome_enable <= metro_reg;
    attack_sel <= attack_reg;
    decay_sel <= decay_reg;
    sustain_sel <= sustain_reg;
    release_sel <= release_reg;
    config_field <= std_logic_vector(field_reg);
    tempo_sel <= tempo_sw;
    waveform_sel <= wave_sw;
    volume_sel <= volume_sw;

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            mode_reg <= "00";
            mode_prev <= "00";
            record_reg <= '0';
            play_reg <= '0';
            metro_reg <= '0';
            field_reg <= (others => '0');
            attack_reg <= "00";
            decay_reg <= "00";
            sustain_reg <= "01";
            release_reg <= "01";
        elsif rising_edge(clk) then
            mode_reg <= mode_switch;

            if mode_switch /= mode_prev then
                record_reg <= '0';
                play_reg <= '0';
                if mode_switch = "11" then
                    field_reg <= (others => '0');
                end if;
                mode_prev <= mode_switch;
            else
                if key1_pulse = '1' then
                    case mode_switch is
                        when "00" =>
                            metro_reg <= not metro_reg;
                        when "01" =>
                            record_reg <= not record_reg;
                        when "10" =>
                            play_reg <= not play_reg;
                        when others =>
                            field_reg <= field_reg + 1;
                    end case;
                end if;
            end if;

            if mode_switch = "11" then
                case field_reg is
                    when "00" => attack_reg <= adsr_value_sw;
                    when "01" => decay_reg <= adsr_value_sw;
                    when "10" => sustain_reg <= adsr_value_sw;
                    when others => release_reg <= adsr_value_sw;
                end case;
            end if;

            if play_done = '1' then
                play_reg <= '0';
            end if;
        end if;
    end process;
end architecture;
