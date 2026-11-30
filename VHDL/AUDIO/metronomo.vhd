library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity metronomo is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        sample_tick  : in  std_logic;
        enable       : in  std_logic;
        tempo_sel    : in  std_logic_vector(1 downto 0);
        sample_out   : out signed(15 downto 0)
    );
end entity;

architecture rtl of metronomo is
    signal beat_count : natural range 0 to 48000 := 0;
    signal click_left : natural range 0 to 1200 := 0;
    signal tone_count : natural range 0 to 23 := 0;
    signal tone_state : std_logic := '0';
    signal sample_reg : signed(15 downto 0) := (others => '0');

    function beat_samples(sel : std_logic_vector(1 downto 0)) return integer is
    begin
        case sel is
            when "00" => return 48000; -- 60 BPM
            when "01" => return 32000; -- 90 BPM
            when "10" => return 24000; -- 120 BPM
            when others => return 19200;-- 150 BPM
        end case;
    end function;
begin
    sample_out <= sample_reg;

    process(clk, reset_n)
        variable interval_v : integer;
    begin
        if reset_n = '0' then
            beat_count <= 0;
            click_left <= 0;
            tone_count <= 0;
            tone_state <= '0';
            sample_reg <= (others => '0');
        elsif rising_edge(clk) then
            if sample_tick = '1' then
                if enable = '0' then
                    beat_count <= 0;
                    click_left <= 0;
                    tone_count <= 0;
                    tone_state <= '0';
                    sample_reg <= (others => '0');
                else
                    interval_v := beat_samples(tempo_sel);

                    if beat_count >= interval_v - 1 then
                        beat_count <= 0;
                        click_left <= 1200; -- clic de 25 ms
                        tone_count <= 0;
                        tone_state <= '0';
                    else
                        beat_count <= beat_count + 1;
                    end if;

                    if click_left > 0 then
                        if tone_count = 23 then
                            tone_count <= 0;
                            tone_state <= not tone_state;
                        else
                            tone_count <= tone_count + 1;
                        end if;

                        click_left <= click_left - 1;
                        if tone_state = '1' then
                            sample_reg <= to_signed(5000, 16);
                        else
                            sample_reg <= to_signed(-5000, 16);
                        end if;
                    else
                        sample_reg <= (others => '0');
                    end if;
                end if;
            end if;
        end if;
    end process;
end architecture;
