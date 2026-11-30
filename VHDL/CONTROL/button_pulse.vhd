library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity button_pulse is
    generic (
        DEBOUNCE_MS : positive := 20
    );
    port (
        clk        : in  std_logic;
        reset_n    : in  std_logic;
        tick_1ms   : in  std_logic;
        button_n   : in  std_logic;
        pulse      : out std_logic
    );
end entity;

architecture rtl of button_pulse is
    signal stable_n : std_logic := '1';
    signal count    : natural range 0 to DEBOUNCE_MS := 0;
    signal pulse_reg : std_logic := '0';
begin
    pulse <= pulse_reg;

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            stable_n <= '1';
            count <= 0;
            pulse_reg <= '0';
        elsif rising_edge(clk) then
            pulse_reg <= '0';
            if tick_1ms = '1' then
                if button_n = stable_n then
                    count <= 0;
                elsif count >= DEBOUNCE_MS - 1 then
                    stable_n <= button_n;
                    count <= 0;
                    if button_n = '0' then
                        pulse_reg <= '1';
                    end if;
                else
                    count <= count + 1;
                end if;
            end if;
        end if;
    end process;
end architecture;
