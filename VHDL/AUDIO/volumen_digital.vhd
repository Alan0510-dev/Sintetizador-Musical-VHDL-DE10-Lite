library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity volumen_digital is
    port (
        sample_in    : in  signed(15 downto 0);
        envelope     : in  unsigned(15 downto 0);
        volume_sel   : in  std_logic_vector(2 downto 0);
        sample_out   : out signed(15 downto 0)
    );
end entity;

architecture rtl of volumen_digital is
begin
    process(sample_in, envelope, volume_sel)
        variable env_product : signed(32 downto 0);
        variable env_scaled  : signed(15 downto 0);
        variable volume_v    : signed(15 downto 0);
    begin
        env_product := sample_in * signed('0' & envelope);
        env_scaled := resize(shift_right(env_product, 15), 16);

        case volume_sel is
            when "000" =>
                volume_v := (others => '0');             -- mute
            when "001" =>
                volume_v := shift_right(env_scaled, 2);  -- 25 %
            when "010" =>
                volume_v := shift_right(env_scaled, 1);  -- 50 %
            when "011" =>
                volume_v := env_scaled - shift_right(env_scaled, 2); -- 75 %
            when others =>
                volume_v := env_scaled;                  -- 100 %
        end case;

        sample_out <= volume_v;
    end process;
end architecture;
