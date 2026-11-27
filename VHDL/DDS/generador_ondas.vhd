library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity generador_ondas is
    port (
        phase_in       : in  std_logic_vector(31 downto 0);
        waveform_sel   : in  std_logic;
        sample_out     : out signed(15 downto 0)
    );
end entity;

architecture rtl of generador_ondas is
begin
    process(phase_in, waveform_sel)
        variable phase_v : unsigned(31 downto 0);
        variable ramp_v  : unsigned(11 downto 0);
        variable tri_u   : unsigned(11 downto 0);
        variable tri_s   : signed(12 downto 0);
        variable sample_v : signed(15 downto 0);
    begin
        phase_v := unsigned(phase_in);

        if waveform_sel = '0' then
            if phase_v(31) = '1' then
                sample_v := to_signed(8191, 16);
            else
                sample_v := to_signed(-8191, 16);
            end if;
        else
            ramp_v := phase_v(30 downto 19);
            if phase_v(31) = '0' then
                tri_u := ramp_v;
            else
                tri_u := not ramp_v;
            end if;
            tri_s := signed('0' & tri_u) - to_signed(2048, 13);
            sample_v := resize(shift_left(tri_s, 2), 16);
        end if;

        sample_out <= sample_v;
    end process;
end architecture;
