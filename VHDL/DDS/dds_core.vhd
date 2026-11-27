library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity dds_core is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        sample_tick  : in  std_logic;
        retrigger    : in  std_logic;
        note_id      : in  std_logic_vector(4 downto 0);
        phase_out    : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of dds_core is
    type phase_table_t is array (0 to 23) of unsigned(31 downto 0);
    constant PHASE_INC : phase_table_t := (
        0 => to_unsigned(23409859, 32),
        1 => to_unsigned(24801882, 32),
        2 => to_unsigned(26276679, 32),
        3 => to_unsigned(27839171, 32),
        4 => to_unsigned(29494575, 32),
        5 => to_unsigned(31248413, 32),
        6 => to_unsigned(33106541, 32),
        7 => to_unsigned(35075158, 32),
        8 => to_unsigned(37160835, 32),
        9 => to_unsigned(39370534, 32),
        10 => to_unsigned(41711627, 32),
        11 => to_unsigned(44191930, 32),
        12 => to_unsigned(46819719, 32),
        13 => to_unsigned(49603764, 32),
        14 => to_unsigned(52553357, 32),
        15 => to_unsigned(55678342, 32),
        16 => to_unsigned(58989149, 32),
        17 => to_unsigned(62496826, 32),
        18 => to_unsigned(66213081, 32),
        19 => to_unsigned(70150316, 32),
        20 => to_unsigned(74321671, 32),
        21 => to_unsigned(78741067, 32),
        22 => to_unsigned(83423255, 32),
        23 => to_unsigned(88383859, 32)
    );
    signal phase_acc : unsigned(31 downto 0) := (others => '0');
    signal increment : unsigned(31 downto 0);
begin
    phase_out <= std_logic_vector(phase_acc);

    process(note_id)
        variable idx : integer range 0 to 31;
    begin
        idx := to_integer(unsigned(note_id));
        if idx > 23 then
            idx := 0;
        end if;
        increment <= PHASE_INC(idx);
    end process;

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            phase_acc <= (others => '0');
        elsif rising_edge(clk) then
            if retrigger = '1' then
                phase_acc <= (others => '0');
            elsif sample_tick = '1' then
                phase_acc <= phase_acc + increment;
            end if;
        end if;
    end process;
end architecture;
