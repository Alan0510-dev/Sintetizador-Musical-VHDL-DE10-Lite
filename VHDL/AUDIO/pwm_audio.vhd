library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_audio is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        audio_sample : in  signed(15 downto 0);
        pwm_out      : out std_logic
    );
end entity;

architecture rtl of pwm_audio is
    signal carrier : unsigned(7 downto 0) := (others => '0');
    signal duty    : unsigned(7 downto 0);
begin
    -- PWM de 8 bits: 50 MHz / 256 = 195.3125 kHz.
    duty <= unsigned(audio_sample(15 downto 8)) xor x"80";
    pwm_out <= '1' when carrier < duty else '0';

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            carrier <= (others => '0');
        elsif rising_edge(clk) then
            carrier <= carrier + 1;
        end if;
    end process;
end architecture;
