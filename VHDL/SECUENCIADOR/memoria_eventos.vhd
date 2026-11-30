library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memoria_eventos is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        clear        : in  std_logic;
        wr_en        : in  std_logic;
        wr_data      : in  std_logic_vector(20 downto 0);
        rd_addr      : in  unsigned(5 downto 0);
        rd_data      : out std_logic_vector(20 downto 0);
        event_count  : out unsigned(6 downto 0);
        full         : out std_logic
    );
end entity;

architecture rtl of memoria_eventos is
    type memory_t is array (0 to 63) of std_logic_vector(20 downto 0);
    signal memory : memory_t := (others => (others => '0'));
    signal count_reg : unsigned(6 downto 0) := (others => '0');
begin
    event_count <= count_reg;
    full <= '1' when count_reg = to_unsigned(64, 7) else '0';
    rd_data <= memory(to_integer(rd_addr));

    process(clk, reset_n)
        variable addr_v : integer range 0 to 63;
    begin
        if reset_n = '0' then
            count_reg <= (others => '0');
        elsif rising_edge(clk) then
            if clear = '1' then
                count_reg <= (others => '0');
            elsif wr_en = '1' and count_reg < to_unsigned(64, 7) then
                addr_v := to_integer(count_reg(5 downto 0));
                memory(addr_v) <= wr_data;
                count_reg <= count_reg + 1;
            end if;
        end if;
    end process;
end architecture;
