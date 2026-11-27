library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pcf8575_driver is
    generic (
        CLK_FREQ_HZ     : positive := 50000000;
        I2C_FREQ_HZ     : positive := 100000;
        PCF8575_ADDRESS : std_logic_vector(6 downto 0) := "0100000"
    );
    port (
        clk             : in  std_logic;
        reset_n         : in  std_logic;
        req             : in  std_logic;
        read_not_write  : in  std_logic;
        data_in         : in  std_logic_vector(15 downto 0);
        data_out        : out std_logic_vector(15 downto 0);
        busy            : out std_logic;
        done            : out std_logic;
        ack_error       : out std_logic;
        scl             : out std_logic;
        sda_in          : in  std_logic;
        sda_drive_low   : out std_logic
    );
end entity;

architecture rtl of pcf8575_driver is
    type state_t is (IDLE, WAIT_MASTER);
    signal state             : state_t := IDLE;
    signal master_start      : std_logic := '0';
    signal master_busy       : std_logic;
    signal master_done       : std_logic;
    signal master_ack_error  : std_logic;
    signal master_data_rx    : std_logic_vector(15 downto 0);
    signal master_data_tx    : std_logic_vector(15 downto 0) := (others => '1');
    signal rw_reg            : std_logic := '0';
    signal data_out_reg      : std_logic_vector(15 downto 0) := (others => '1');
    signal busy_reg          : std_logic := '0';
    signal done_reg          : std_logic := '0';
    signal error_reg         : std_logic := '0';
begin
    data_out  <= data_out_reg;
    busy      <= busy_reg;
    done      <= done_reg;
    ack_error <= error_reg;

    MASTER_I2C : entity work.i2c_master
        generic map (
            CLK_FREQ_HZ => CLK_FREQ_HZ,
            I2C_FREQ_HZ => I2C_FREQ_HZ
        )
        port map (
            clk => clk,
            reset_n => reset_n,
            start => master_start,
            read_not_write => rw_reg,
            slave_addr => PCF8575_ADDRESS,
            data_tx => master_data_tx,
            data_rx => master_data_rx,
            busy => master_busy,
            done => master_done,
            ack_error => master_ack_error,
            scl => scl,
            sda_in => sda_in,
            sda_drive_low => sda_drive_low
        );

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            state <= IDLE;
            master_start <= '0';
            master_data_tx <= (others => '1');
            rw_reg <= '0';
            data_out_reg <= (others => '1');
            busy_reg <= '0';
            done_reg <= '0';
            error_reg <= '0';
        elsif rising_edge(clk) then
            master_start <= '0';
            done_reg <= '0';
            error_reg <= '0';

            case state is
                when IDLE =>
                    busy_reg <= '0';
                    if req = '1' and master_busy = '0' then
                        master_data_tx <= data_in;
                        rw_reg <= read_not_write;
                        master_start <= '1';
                        busy_reg <= '1';
                        state <= WAIT_MASTER;
                    end if;

                when WAIT_MASTER =>
                    busy_reg <= '1';
                    if master_done = '1' then
                        if rw_reg = '1' then
                            data_out_reg <= master_data_rx;
                        end if;
                        error_reg <= master_ack_error;
                        done_reg <= '1';
                        busy_reg <= '0';
                        state <= IDLE;
                    end if;

                when others =>
                    state <= IDLE;
                    busy_reg <= '0';
            end case;
        end if;
    end process;
end architecture;
