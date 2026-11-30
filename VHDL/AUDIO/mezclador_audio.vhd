library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mezclador_audio is
    port (
        note_sample  : in  signed(15 downto 0);
        metro_sample : in  signed(15 downto 0);
        audio_sample : out signed(15 downto 0)
    );
end entity;

architecture rtl of mezclador_audio is
begin
    process(note_sample, metro_sample)
        variable sum_v : signed(16 downto 0);
    begin
        sum_v := resize(note_sample, 17) + resize(metro_sample, 17);
        if sum_v > to_signed(32767, 17) then
            audio_sample <= to_signed(32767, 16);
        elsif sum_v < to_signed(-32768, 17) then
            audio_sample <= to_signed(-32768, 16);
        else
            audio_sample <= resize(sum_v, 16);
        end if;
    end process;
end architecture;
