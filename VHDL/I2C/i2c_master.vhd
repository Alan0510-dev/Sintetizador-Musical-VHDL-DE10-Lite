library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity i2c_master is
    generic (
        CLK_FREQ_HZ : positive := 50000000;
        I2C_FREQ_HZ : positive := 100000
    );
    port (
        clk            : in  std_logic;
        reset_n        : in  std_logic;
        start          : in  std_logic;
        read_not_write : in  std_logic;
        slave_addr     : in  std_logic_vector(6 downto 0);
        data_tx        : in  std_logic_vector(15 downto 0);
        data_rx        : out std_logic_vector(15 downto 0);
        busy           : out std_logic;
        done           : out std_logic;
        ack_error      : out std_logic;
        scl            : out std_logic;
        sda_in         : in  std_logic;
        sda_drive_low  : out std_logic
    );
end entity;

architecture rtl of i2c_master is
    constant HALF_PERIOD : positive := CLK_FREQ_HZ / (2 * I2C_FREQ_HZ);

    type state_t is (
        IDLE, START_A, START_B, START_C,
        TX_SETUP, TX_HIGH, TX_FALL,
        ACK_SETUP, ACK_HIGH, ACK_FALL,
        RX_LOW, RX_HIGH,
        MACK_SETUP, MACK_HIGH, MACK_FALL,
        MNACK_SETUP, MNACK_HIGH, MNACK_FALL,
        STOP_A, STOP_B, STOP_C, FINISH
    );

    signal state          : state_t := IDLE;
    signal divider_count  : natural range 0 to HALF_PERIOD - 1 := 0;
    signal scl_reg        : std_logic := '1';
    signal sda_low_reg    : std_logic := '0';
    signal busy_reg       : std_logic := '0';
    signal done_reg       : std_logic := '0';
    signal error_reg      : std_logic := '0';

    signal rw_reg         : std_logic := '0';
    signal tx_reg         : std_logic_vector(15 downto 0) := (others => '1');
    signal tx_byte        : std_logic_vector(7 downto 0) := (others => '1');
    signal tx_stage       : integer range 0 to 2 := 0;
    signal rx_stage       : integer range 0 to 1 := 0;
    signal bit_index      : integer range 0 to 7 := 7;
    signal rx_shift       : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_reg         : std_logic_vector(15 downto 0) := (others => '1');
begin
    assert CLK_FREQ_HZ >= (2 * I2C_FREQ_HZ)
        report "CLK_FREQ_HZ debe ser al menos dos veces I2C_FREQ_HZ"
        severity failure;

    scl           <= scl_reg;
    sda_drive_low <= sda_low_reg;
    busy          <= busy_reg;
    done          <= done_reg;
    ack_error     <= error_reg;
    data_rx       <= rx_reg;

    process(clk, reset_n)
        variable tick_now : boolean;
        variable rx_next  : std_logic_vector(7 downto 0);
    begin
        if reset_n = '0' then
            state         <= IDLE;
            divider_count <= 0;
            scl_reg       <= '1';
            sda_low_reg   <= '0';
            busy_reg      <= '0';
            done_reg      <= '0';
            error_reg     <= '0';
            rw_reg        <= '0';
            tx_reg        <= (others => '1');
            tx_byte       <= (others => '1');
            tx_stage      <= 0;
            rx_stage      <= 0;
            bit_index     <= 7;
            rx_shift      <= (others => '0');
            rx_reg        <= (others => '1');
        elsif rising_edge(clk) then
            done_reg <= '0';
            tick_now := false;

            if divider_count = HALF_PERIOD - 1 then
                divider_count <= 0;
                tick_now := true;
            else
                divider_count <= divider_count + 1;
            end if;

            if state = IDLE then
                scl_reg     <= '1';
                sda_low_reg <= '0';
                busy_reg    <= '0';

                if start = '1' then
                    rw_reg        <= read_not_write;
                    tx_reg        <= data_tx;
                    tx_byte       <= slave_addr & read_not_write;
                    tx_stage      <= 0;
                    rx_stage      <= 0;
                    bit_index     <= 7;
                    rx_shift      <= (others => '0');
                    error_reg     <= '0';
                    busy_reg      <= '1';
                    divider_count <= 0;
                    state         <= START_A;
                end if;

            elsif tick_now then
                case state is
                    when START_A =>
                        scl_reg <= '1';
                        sda_low_reg <= '0';
                        state <= START_B;

                    when START_B =>
                        scl_reg <= '1';
                        sda_low_reg <= '1';
                        state <= START_C;

                    when START_C =>
                        scl_reg <= '0';
                        sda_low_reg <= '1';
                        bit_index <= 7;
                        state <= TX_SETUP;

                    when TX_SETUP =>
                        scl_reg <= '0';
                        if tx_byte(bit_index) = '0' then
                            sda_low_reg <= '1';
                        else
                            sda_low_reg <= '0';
                        end if;
                        state <= TX_HIGH;

                    when TX_HIGH =>
                        scl_reg <= '1';
                        state <= TX_FALL;

                    when TX_FALL =>
                        scl_reg <= '0';
                        if bit_index = 0 then
                            sda_low_reg <= '0';
                            state <= ACK_SETUP;
                        else
                            bit_index <= bit_index - 1;
                            state <= TX_SETUP;
                        end if;

                    when ACK_SETUP =>
                        scl_reg <= '0';
                        sda_low_reg <= '0';
                        state <= ACK_HIGH;

                    when ACK_HIGH =>
                        scl_reg <= '1';
                        if sda_in = '1' then
                            error_reg <= '1';
                            state <= STOP_A;
                        else
                            state <= ACK_FALL;
                        end if;

                    when ACK_FALL =>
                        scl_reg <= '0';
                        if tx_stage = 0 then
                            if rw_reg = '0' then
                                tx_stage <= 1;
                                tx_byte <= tx_reg(7 downto 0);
                                bit_index <= 7;
                                state <= TX_SETUP;
                            else
                                rx_stage <= 0;
                                rx_shift <= (others => '0');
                                bit_index <= 7;
                                state <= RX_LOW;
                            end if;
                        elsif tx_stage = 1 then
                            tx_stage <= 2;
                            tx_byte <= tx_reg(15 downto 8);
                            bit_index <= 7;
                            state <= TX_SETUP;
                        else
                            state <= STOP_A;
                        end if;

                    when RX_LOW =>
                        scl_reg <= '0';
                        sda_low_reg <= '0';
                        state <= RX_HIGH;

                    when RX_HIGH =>
                        scl_reg <= '1';
                        rx_next := rx_shift(6 downto 0) & sda_in;
                        rx_shift <= rx_next;
                        if bit_index = 0 then
                            if rx_stage = 0 then
                                rx_reg(7 downto 0) <= rx_next;
                                state <= MACK_SETUP;
                            else
                                rx_reg(15 downto 8) <= rx_next;
                                state <= MNACK_SETUP;
                            end if;
                        else
                            bit_index <= bit_index - 1;
                            state <= RX_LOW;
                        end if;

                    when MACK_SETUP =>
                        scl_reg <= '0';
                        sda_low_reg <= '1';
                        state <= MACK_HIGH;

                    when MACK_HIGH =>
                        scl_reg <= '1';
                        state <= MACK_FALL;

                    when MACK_FALL =>
                        scl_reg <= '0';
                        sda_low_reg <= '0';
                        rx_stage <= 1;
                        bit_index <= 7;
                        rx_shift <= (others => '0');
                        state <= RX_LOW;

                    when MNACK_SETUP =>
                        scl_reg <= '0';
                        sda_low_reg <= '0';
                        state <= MNACK_HIGH;

                    when MNACK_HIGH =>
                        scl_reg <= '1';
                        state <= MNACK_FALL;

                    when MNACK_FALL =>
                        scl_reg <= '0';
                        state <= STOP_A;

                    when STOP_A =>
                        scl_reg <= '0';
                        sda_low_reg <= '1';
                        state <= STOP_B;

                    when STOP_B =>
                        scl_reg <= '1';
                        sda_low_reg <= '1';
                        state <= STOP_C;

                    when STOP_C =>
                        scl_reg <= '1';
                        sda_low_reg <= '0';
                        state <= FINISH;

                    when FINISH =>
                        scl_reg <= '1';
                        sda_low_reg <= '0';
                        busy_reg <= '0';
                        done_reg <= '1';
                        state <= IDLE;

                    when others =>
                        state <= IDLE;
                        scl_reg <= '1';
                        sda_low_reg <= '0';
                        busy_reg <= '0';
                end case;
            end if;
        end if;
    end process;
end architecture;
