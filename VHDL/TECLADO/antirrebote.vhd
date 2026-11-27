library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity antirrebote is
    generic (
        DEBOUNCE_SCANS : positive := 5
    );
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        scan_valid   : in  std_logic;
        keys_raw     : in  std_logic_vector(23 downto 0);
        keys_stable  : out std_logic_vector(23 downto 0)
    );
end entity;

architecture rtl of antirrebote is
    type count_array_t is array (0 to 23) of natural range 0 to DEBOUNCE_SCANS;
    signal count_array : count_array_t := (others => 0);
    signal stable_reg  : std_logic_vector(23 downto 0) := (others => '0');
begin
    keys_stable <= stable_reg;

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            count_array <= (others => 0);
            stable_reg <= (others => '0');
        elsif rising_edge(clk) then
            if scan_valid = '1' then
                for i in 0 to 23 loop
                    if keys_raw(i) = stable_reg(i) then
                        count_array(i) <= 0;
                    elsif count_array(i) >= DEBOUNCE_SCANS - 1 then
                        stable_reg(i) <= keys_raw(i);
                        count_array(i) <= 0;
                    else
                        count_array(i) <= count_array(i) + 1;
                    end if;
                end loop;
            end if;
        end if;
    end process;
end architecture;
