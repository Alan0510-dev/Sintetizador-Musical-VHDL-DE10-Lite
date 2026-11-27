library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity teclado_scan is
    port (
        clk                : in  std_logic;
        reset_n            : in  std_logic;
        pcf_req            : out std_logic;
        pcf_read_not_write : out std_logic;
        pcf_data_in        : out std_logic_vector(15 downto 0);
        pcf_data_out       : in  std_logic_vector(15 downto 0);
        pcf_busy           : in  std_logic;
        pcf_done           : in  std_logic;
        pcf_ack_error      : in  std_logic;
        keys_raw           : out std_logic_vector(23 downto 0);
        scan_valid         : out std_logic;
        error_i2c          : out std_logic
    );
end entity;

architecture rtl of teclado_scan is
    type state_t is (
        INIT_SEND, INIT_WAIT,
        ROW_WRITE_SEND, ROW_WRITE_WAIT,
        ROW_READ_SEND, ROW_READ_WAIT,
        RESTORE_SEND, RESTORE_WAIT
    );
    signal state       : state_t := INIT_SEND;
    signal row_index   : integer range 0 to 5 := 0;
    signal keys_reg    : std_logic_vector(23 downto 0) := (others => '0');
    signal req_reg     : std_logic := '0';
    signal rw_reg      : std_logic := '0';
    signal data_reg    : std_logic_vector(15 downto 0) := (others => '1');
    signal valid_reg   : std_logic := '0';
    signal error_reg   : std_logic := '0';
begin
    pcf_req            <= req_reg;
    pcf_read_not_write <= rw_reg;
    pcf_data_in        <= data_reg;
    keys_raw           <= keys_reg;
    scan_valid         <= valid_reg;
    error_i2c          <= error_reg;

    process(clk, reset_n)
        variable word_v : std_logic_vector(15 downto 0);
    begin
        if reset_n = '0' then
            state <= INIT_SEND;
            row_index <= 0;
            keys_reg <= (others => '0');
            req_reg <= '0';
            rw_reg <= '0';
            data_reg <= (others => '1');
            valid_reg <= '0';
            error_reg <= '0';
        elsif rising_edge(clk) then
            req_reg <= '0';
            valid_reg <= '0';
            error_reg <= '0';

            case state is
                when INIT_SEND =>
                    if pcf_busy = '0' then
                        data_reg <= x"FFFF";
                        rw_reg <= '0';
                        req_reg <= '1';
                        state <= INIT_WAIT;
                    end if;

                when INIT_WAIT =>
                    if pcf_done = '1' then
                        if pcf_ack_error = '1' then
                            error_reg <= '1';
                            state <= INIT_SEND;
                        else
                            row_index <= 0;
                            keys_reg <= (others => '0');
                            state <= ROW_WRITE_SEND;
                        end if;
                    end if;

                when ROW_WRITE_SEND =>
                    if pcf_busy = '0' then
                        word_v := (others => '1');
                        if row_index < 3 then
                            word_v(row_index) := '0';       -- P00, P01, P02
                        else
                            word_v(8 + row_index - 3) := '0'; -- P10, P11, P12
                        end if;
                        data_reg <= word_v;
                        rw_reg <= '0';
                        req_reg <= '1';
                        state <= ROW_WRITE_WAIT;
                    end if;

                when ROW_WRITE_WAIT =>
                    if pcf_done = '1' then
                        if pcf_ack_error = '1' then
                            error_reg <= '1';
                            state <= INIT_SEND;
                        else
                            state <= ROW_READ_SEND;
                        end if;
                    end if;

                when ROW_READ_SEND =>
                    if pcf_busy = '0' then
                        rw_reg <= '1';
                        req_reg <= '1';
                        state <= ROW_READ_WAIT;
                    end if;

                when ROW_READ_WAIT =>
                    if pcf_done = '1' then
                        if pcf_ack_error = '1' then
                            error_reg <= '1';
                            state <= INIT_SEND;
                        else
                            for col in 0 to 3 loop
                                if row_index < 3 then
                                    keys_reg(row_index * 4 + col) <= not pcf_data_out(4 + col);
                                else
                                    keys_reg(12 + (row_index - 3) * 4 + col) <= not pcf_data_out(4 + col);
                                end if;
                            end loop;

                            if row_index = 5 then
                                valid_reg <= '1';
                                state <= RESTORE_SEND;
                            else
                                row_index <= row_index + 1;
                                state <= ROW_WRITE_SEND;
                            end if;
                        end if;
                    end if;

                when RESTORE_SEND =>
                    if pcf_busy = '0' then
                        data_reg <= x"FFFF";
                        rw_reg <= '0';
                        req_reg <= '1';
                        state <= RESTORE_WAIT;
                    end if;

                when RESTORE_WAIT =>
                    if pcf_done = '1' then
                        if pcf_ack_error = '1' then
                            error_reg <= '1';
                            state <= INIT_SEND;
                        else
                            row_index <= 0;
                            keys_reg <= (others => '0');
                            state <= ROW_WRITE_SEND;
                        end if;
                    end if;

                when others =>
                    state <= INIT_SEND;
                    keys_reg <= (others => '0');
            end case;
        end if;
    end process;
end architecture;
