library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity secuenciador is
    port (
        clk          : in  std_logic;
        reset_n      : in  std_logic;
        tick_1ms     : in  std_logic;

        record_active : in std_logic;
        play_active   : in std_logic;
        live_gate     : in std_logic;
        live_note     : in std_logic_vector(4 downto 0);

        mem_count     : in  unsigned(6 downto 0);
        mem_rd_data   : in  std_logic_vector(20 downto 0);
        mem_rd_addr   : out unsigned(5 downto 0);
        mem_clear     : out std_logic;
        mem_wr_en     : out std_logic;
        mem_wr_data   : out std_logic_vector(20 downto 0);
        mem_full      : in  std_logic;

        play_gate     : out std_logic;
        play_note     : out std_logic_vector(4 downto 0);
        play_done     : out std_logic
    );
end entity;

architecture rtl of secuenciador is
    type play_state_t is (PLAY_IDLE, PLAY_LOAD, PLAY_WAIT);
    signal play_state : play_state_t := PLAY_IDLE;

    signal record_d : std_logic := '0';
    signal play_d   : std_logic := '0';
    signal prev_gate : std_logic := '0';
    signal prev_note : std_logic_vector(4 downto 0) := (others => '0');
    signal duration_ms : unsigned(14 downto 0) := (others => '0');

    signal mem_clear_reg : std_logic := '0';
    signal mem_wr_reg    : std_logic := '0';
    signal mem_wr_data_reg : std_logic_vector(20 downto 0) := (others => '0');

    signal play_addr_reg : unsigned(5 downto 0) := (others => '0');
    signal play_remaining : unsigned(14 downto 0) := (others => '0');
    signal play_gate_reg : std_logic := '0';
    signal play_note_reg : std_logic_vector(4 downto 0) := (others => '0');
    signal play_done_reg : std_logic := '0';
begin
    mem_clear <= mem_clear_reg;
    mem_wr_en <= mem_wr_reg;
    mem_wr_data <= mem_wr_data_reg;
    mem_rd_addr <= play_addr_reg;
    play_gate <= play_gate_reg;
    play_note <= play_note_reg;
    play_done <= play_done_reg;

    process(clk, reset_n)
        variable duration_v : unsigned(14 downto 0);
        variable next_addr_v : unsigned(6 downto 0);
    begin
        if reset_n = '0' then
            record_d <= '0';
            play_d <= '0';
            prev_gate <= '0';
            prev_note <= (others => '0');
            duration_ms <= (others => '0');
            mem_clear_reg <= '0';
            mem_wr_reg <= '0';
            mem_wr_data_reg <= (others => '0');
            play_state <= PLAY_IDLE;
            play_addr_reg <= (others => '0');
            play_remaining <= (others => '0');
            play_gate_reg <= '0';
            play_note_reg <= (others => '0');
            play_done_reg <= '0';
        elsif rising_edge(clk) then
            mem_clear_reg <= '0';
            mem_wr_reg <= '0';
            play_done_reg <= '0';

            -- Grabacion: cada cambio de nota o silencio cierra un evento.
            if record_active = '1' and record_d = '0' then
                mem_clear_reg <= '1';
                prev_gate <= live_gate;
                prev_note <= live_note;
                duration_ms <= (others => '0');
            elsif record_active = '1' and tick_1ms = '1' then
                if live_gate /= prev_gate or (live_gate = '1' and live_note /= prev_note) then
                    duration_v := duration_ms;
                    if duration_v = 0 then duration_v := to_unsigned(1, 15); end if;
                    mem_wr_data_reg <= prev_gate & prev_note & std_logic_vector(duration_v);
                    if mem_full = '0' then mem_wr_reg <= '1'; end if;
                    prev_gate <= live_gate;
                    prev_note <= live_note;
                    duration_ms <= (others => '0');
                elsif duration_ms < to_unsigned(32767, 15) then
                    duration_ms <= duration_ms + 1;
                end if;
            elsif record_active = '0' and record_d = '1' then
                duration_v := duration_ms;
                if duration_v = 0 then duration_v := to_unsigned(1, 15); end if;
                mem_wr_data_reg <= prev_gate & prev_note & std_logic_vector(duration_v);
                if mem_full = '0' then mem_wr_reg <= '1'; end if;
            end if;
            record_d <= record_active;

            -- Reproduccion: cada palabra guarda gate, nota y duracion en ms.
            if play_active = '0' then
                if play_d = '1' then
                    play_state <= PLAY_IDLE;
                    play_gate_reg <= '0';
                end if;
            else
                case play_state is
                    when PLAY_IDLE =>
                        if play_d = '0' then
                            if mem_count /= to_unsigned(0, 7) then
                                play_addr_reg <= (others => '0');
                                play_state <= PLAY_LOAD;
                            else
                                play_done_reg <= '1';
                            end if;
                        end if;

                    when PLAY_LOAD =>
                        play_gate_reg <= mem_rd_data(20);
                        play_note_reg <= mem_rd_data(19 downto 15);
                        if unsigned(mem_rd_data(14 downto 0)) = to_unsigned(0, 15) then
                            play_remaining <= to_unsigned(1, 15);
                        else
                            play_remaining <= unsigned(mem_rd_data(14 downto 0));
                        end if;
                        play_state <= PLAY_WAIT;

                    when PLAY_WAIT =>
                        if tick_1ms = '1' then
                            if play_remaining > to_unsigned(1, 15) then
                                play_remaining <= play_remaining - 1;
                            else
                                next_addr_v := resize(play_addr_reg, 7) + 1;
                                if next_addr_v < mem_count then
                                    play_addr_reg <= play_addr_reg + 1;
                                    play_state <= PLAY_LOAD;
                                else
                                    play_gate_reg <= '0';
                                    play_done_reg <= '1';
                                    play_state <= PLAY_IDLE;
                                end if;
                            end if;
                        end if;

                    when others =>
                        play_state <= PLAY_IDLE;
                        play_gate_reg <= '0';
                end case;
            end if;
            play_d <= play_active;
        end if;
    end process;
end architecture;
