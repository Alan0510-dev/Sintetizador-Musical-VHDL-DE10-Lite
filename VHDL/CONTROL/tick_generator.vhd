library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tick_generator is
    generic (
        CLK_FREQ_HZ : positive := 50000000;
        SAMPLE_RATE : positive := 48000
    );
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        sample_tick  : out std_logic;
        tick_1ms     : out std_logic
    );
end entity;

architecture rtl of tick_generator is
    -- Incremento fraccional para 48 kHz con reloj de 50 MHz.
    -- Si se cambian los genericos, recalcular este valor.
    constant PHASE_INCREMENT : natural := 4123166;
    signal phase_acc : unsigned(31 downto 0) := (others => '0');
    signal sample_reg : std_logic := '0';
    signal ms_count : natural range 0 to (CLK_FREQ_HZ / 1000) - 1 := 0;
    signal ms_reg : std_logic := '0';
begin
    sample_tick <= sample_reg;
    tick_1ms <= ms_reg;

    process(clk, reset_n)
        variable sum_v : unsigned(32 downto 0);
    begin
        if reset_n = '0' then
            phase_acc <= (others => '0');
            sample_reg <= '0';
            ms_count <= 0;
            ms_reg <= '0';
        elsif rising_edge(clk) then
            sample_reg <= '0';
            ms_reg <= '0';

            sum_v := ('0' & phase_acc) + to_unsigned(PHASE_INCREMENT, 33);
            phase_acc <= sum_v(31 downto 0);
            if sum_v(32) = '1' then
                sample_reg <= '1';
            end if;

            if ms_count = (CLK_FREQ_HZ / 1000) - 1 then
                ms_count <= 0;
                ms_reg <= '1';
            else
                ms_count <= ms_count + 1;
            end if;
        end if;
    end process;
end architecture;
